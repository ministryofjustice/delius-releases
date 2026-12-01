
import argparse
import logging
import os
import re
import sys

import boto3
from botocore.exceptions import ClientError, BotoCoreError


logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)
logger = logging.getLogger(__name__)

ecs = boto3.client("ecs")

READ_ONLY_ENV_VARS = {
    "READ_ONLY_MODE": "true",
    "READ_ONLY_GROUP_NAME": "Read Only Mode",
    "READ_ONLY_MODE_APPEND_APP_NAME": "- READ ONLY"
}

def parse_arguments():
    parser = argparse.ArgumentParser(
        description="Enable or disable ECS read-only mode."
    )

    parser.add_argument(
        "--environment",
        required=True
    )

    parser.add_argument(
        "--mode",
        required=True,
        choices=["enable", "disable"]
    )

    parser.add_argument(
        "--service",
        required=True,
        choices=["weblogic", "weblogic-eis"],
        help="ECS service to update."
    )

    return parser.parse_args()


def discover_cluster(environment):
    cluster_name = f"delius-core-{environment}-cluster"

    logger.info("Discovering ECS cluster: %s", cluster_name)

    response = ecs.describe_clusters(
        clusters=[cluster_name]
    )

    clusters = [
        cluster for cluster in response["clusters"]
        if cluster["status"] == "ACTIVE"
    ]

    if len(clusters) != 1:
        raise RuntimeError(
            f"Expected one active ECS cluster, found {len(clusters)}."
        )

    return cluster_name


def discover_service(cluster_name, environment, service_type):
    service_name = f"{environment}-{service_type}"

    logger.info("Discovering ECS service: %s", service_name)

    response = ecs.describe_services(
        cluster=cluster_name,
        services=[service_name]
    )

    services = response["services"]

    if len(services) != 1 or services[0]["status"] != "ACTIVE":
        raise RuntimeError(
            f"ECS service {service_name} was not found or is inactive."
        )

    logger.info("Discovered ECS service: %s", service_name)

    return service_name


def get_task_definition(cluster_name, service_name):
    services = ecs.describe_services(
        cluster=cluster_name,
        services=[service_name]
    )["services"]

    if len(services) != 1 or services[0]["status"] != "ACTIVE":
        raise RuntimeError(
            f"ECS service {service_name} was not found or is inactive."
        )

    service = services[0]

    task_definition = ecs.describe_task_definition(
        taskDefinition=service["taskDefinition"]
    )["taskDefinition"]

    return task_definition, service

def is_already_in_requested_mode(task_definition, read_only_mode,container_name):
    containers = [
        container for container in task_definition["containerDefinitions"]
        if container["name"] == container_name
    ]

    if len(containers) != 1:
        raise RuntimeError(
            f"Expected exactly one container named '{container_name}'."
            f"Found {len(containers)}."
        )

    environment = {
        variable["name"]: variable["value"]
        for variable in containers[0].get("environment", [])
    }

    jdbc_url = environment.get("JDBC_URL")

    if not jdbc_url:
        raise RuntimeError("JDBC_URL environment variable not found.")

    expected_suffix = "_RO" if read_only_mode else "_TAF"

    jdbc_matches = (
        expected_suffix in jdbc_url
        and (
            "_TAF" not in jdbc_url if read_only_mode
            else "_RO" not in jdbc_url
        )
    )

    expected_variables = {
        "READ_ONLY_MODE": "true",
        "READ_ONLY_GROUP_NAME": "Read Only Mode",
        "READ_ONLY_MODE_APPEND_APP_NAME": "- READ ONLY"
    }

    if read_only_mode:
        variables_match = all(
            environment.get(name) == value
            for name, value in expected_variables.items()
        )
    else:
        variables_match = all(
            name not in environment
            for name in expected_variables
        )

    return jdbc_matches and variables_match

def update_jdbc_url(url, read_only_mode):
    suffix = "RO" if read_only_mode else "TAF"

    pattern = r"\(SERVICE_NAME=([^_]*)_[^)]*\)"

    updated_url, count = re.subn(
        pattern,
        lambda match: (
            f"(SERVICE_NAME={match.group(1)}_{suffix})"
        ),
        url
    )

    if count != 1:
        raise RuntimeError(
            f"Expected exactly one SERVICE_NAME pattern in JDBC URL; "
            f"found {count}."
        )

    return updated_url


def update_container_environment(task_definition, read_only_mode, container_name):
    containers = task_definition["containerDefinitions"]

    matching = [
        container for container in containers
        if container["name"] == container_name
    ]

    if len(matching) != 1:
        raise RuntimeError(
            f"Expected exactly one container named '{container_name}'. "
            f"Found {len(matching)}."
        )

    container = matching[0]

    environment = container.get("environment", [])

    jdbc_variables = [
    variable for variable in environment
    if variable["name"] == "JDBC_URL"
]

    if len(jdbc_variables) != 1:
        raise RuntimeError(
            f"Expected exactly one JDBC_URL environment variable. "
            f"Found {len(jdbc_variables)}."
        )

    jdbc_variable = jdbc_variables[0]

    jdbc_variable["value"] = update_jdbc_url(
        jdbc_variable["value"],
        read_only_mode
    )

    logger.info(
        "Updated JDBC URL using %s",
        jdbc_variable["name"]
    )

    # Remove existing read-only application variables.
    environment = [
        variable for variable in environment
        if variable["name"] not in READ_ONLY_ENV_VARS
    ]

    # Add read-only application variables when enabling.
    if read_only_mode:
        for name, value in READ_ONLY_ENV_VARS.items():
            environment.append({
                "name": name,
                "value": value
            })

    container["environment"] = environment

    return task_definition


def register_task_definition(task_definition):
    metadata_fields = [
        "taskDefinitionArn",
        "revision",
        "status",
        "requiresAttributes",
        "compatibilities",
        "registeredAt",
        "registeredBy",
        "deregisteredAt"
    ]

    for field in metadata_fields:
        task_definition.pop(field, None)

    logger.info("Registering new ECS task definition...")

    response = ecs.register_task_definition(
        **task_definition
    )

    arn = response["taskDefinition"]["taskDefinitionArn"]

    logger.info("Registered task definition: %s", arn)

    return arn


def deploy_service(cluster_name, service_name, task_definition_arn):
    logger.info("Updating ECS service...")

    ecs.update_service(
        cluster=cluster_name,
        service=service_name,
        taskDefinition=task_definition_arn
    )

    logger.info("Waiting for ECS service stability...")

    ecs.get_waiter("services_stable").wait(
        cluster=cluster_name,
        services=[service_name],
        WaiterConfig={
            "Delay": 15,
            "MaxAttempts": 80
        }
    )

    logger.info("ECS service successfully deployed.")


def main():
    args = parse_arguments()

    environment = args.environment.removeprefix("preapproved-")
    read_only_mode = args.mode == "enable"

    logger.info(
        "Starting ECS read-only operation: %s (%s)",
        environment,
        args.mode
    )

    cluster_name = discover_cluster(environment)

    service_name = discover_service(
        cluster_name,
        environment,
        args.service
    )

    task_definition, service = get_task_definition(
        cluster_name,
        service_name
    )

    if service["desiredCount"] == 0:
        logger.info(
            "Skipping %s because desired task count is 0.",
            service_name
        )
        return

    if is_already_in_requested_mode(
        task_definition,
        read_only_mode,
        args.service
    ):
        logger.info(
            "%s is already in the requested read-only state. "
            "Skipping deployment.",
            service_name
        )
        return

    task_definition = update_container_environment(
        task_definition,
        read_only_mode,
        args.service
    )

    new_task_definition_arn = register_task_definition(
        task_definition
    )

    deploy_service(
        cluster_name,
        service_name,
        new_task_definition_arn
    )

    logger.info("ECS read-only operation completed.")


if __name__ == "__main__":
    try:
        main()
    except (ClientError, BotoCoreError, RuntimeError, ValueError, KeyError) as error:
        logger.error("ECS operation failed: %s", error)
        sys.exit(1)
