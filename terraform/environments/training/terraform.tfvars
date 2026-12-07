vpc_id                 = "vpc-0a16bb6858dd27aea"
account_name           = "production"
short_environment_name = "training"
weblogic_tg_name       = "training-weblogic-b46e"
weblogic_eis_tg_name   = "training-weblogic-eis-7476"
is_production          = true

services = {
  weblogic = {
    container_port       = 8080
    container_memory     = 4096
    container_cpu        = 1024
    task_count           = 2
    grace_period_seconds = 480
  }

  weblogic-eis = {
    container_port       = 8080
    container_memory     = 4096
    container_cpu        = 1024
    task_count           = 1
    grace_period_seconds = 600
  }
}

weblogic_params = {
  AWS_REGION                        = "eu-west-2"
  COOKIE_SECURE                     = "true"
  DMS_HOST                          = "hmpps-delius-alfresco-training.apps.live.cloud-platform.service.justice.gov.uk"
  DMS_OFFICE_URI_HOST               = "hmpps-delius-alfresco-training.apps.live.cloud-platform.service.justice.gov.uk"
  DMS_OFFICE_URI_PORT               = "443"
  DMS_PORT                          = "443"
  DMS_PROTOCOL                      = "https"
  EIS_USER_CONTEXT                  = "cn=EISUsers,ou=Users,dc=moj,dc=com"
  # ELASTICSEARCH_URL                 = "https://probation-search-dev.hmpps.service.justice.gov.uk/delius"
  # GDPR_URL                          = "https://delius-gdpr-ui-test.hmpps.service.justice.gov.uk/gdpr/ui/"
  # JDBC_URL                          = "jdbc:oracle:thin:@(DESCRIPTION=(LOAD_BALANCE=OFF)(FAILOVER=ON)(CONNECT_TIMEOUT=10)(RETRY_COUNT=3)(ADDRESS_LIST=(ADDRESS=(PROTOCOL=tcp)(HOST=delius-core-training-db-1.hmpps-test.modernisation-platform.internal)(PORT=1521)))(CONNECT_DATA=(SERVICE_NAME=TRNDA_TAF)))"
  JDBC_USERNAME                     = "delius_pool"
  LDAP_HOST                         = "ldap.training.delius-core-training.hmpps-production.modernisation-platform.service.justice.gov.uk"
  LDAP_PRINCIPAL                    = "cn=admin,dc=moj,dc=com"
  LOG_LEVEL_NDELIUS                 = "DEBUG"
  # MERGE_API_URL                     = "https://delius-merge-api-test.hmpps.service.justice.gov.uk/merge/api/"
  # MERGE_OAUTH_URL                   = "https://delius-user-management-test.hmpps.service.justice.gov.uk/umt/"
  # MERGE_URL                         = "https://delius-merge-ui-test.hmpps.service.justice.gov.uk/merge/ui/"
  NDELIUS_CLIENT_ID                 = "NDelius"
  PASSWORD_RESET_URL                = "https://pwm.training.delius-core-training.hmpps-production.modernisation-platform.service.justice.gov.uk/public/forgottenpassword"
  PDFCREATION_TEMPLATES             = "shortFormatPreSentenceReport|paroleParom1Report|oralReport"
  # PDFCREATION_URL                   = "https://ndelius-new-tech-test.hmpps.service.justice.gov.uk/newTech"
  TZ                                = "Europe/London"
  # USERMANAGEMENT_URL                = "https://delius-user-management-test.hmpps.service.justice.gov.uk/umt/"
  USER_CONTEXT                      = "ou=Users,dc=moj,dc=com"
  USER_MEM_ARGS                     = "-XX:MaxRAMPercentage=75.0"
}