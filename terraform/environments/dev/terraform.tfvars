vpc_id                 = "vpc-01d7a2da8f9f1dfec"
account_name           = "development"
short_environment_name = "dev"
weblogic_tg_name       = "dev-weblogic-9a8b"
weblogic_eis_tg_name   = "dev-weblogic-eis-5fe9"
is_production          = false

services = {
  weblogic = {
    container_port       = 8080
    container_memory     = 4096
    container_cpu        = 1024
    task_count           = 1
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
  API_CLIENT_ID                     = "delius-ui-client"
  AWS_REGION                        = "eu-west-2"
  BREACH_NOTICE_API_URL             = "https://breach-notice-api-dev.hmpps.service.justice.gov.uk"
  BREACH_NOTICE_UI_URL_FORMAT       = "https://breach-notice-dev.hmpps.service.justice.gov.uk/breach-notice/%s"
  COOKIE_SECURE                     = "true"
  COSSO_API_URL                     = "https://cosso-api-dev.hmpps.service.justice.gov.uk/cosso"
  COSSO_UI_URL_FORMAT               = "https://cosso-ui-dev.hmpps.service.justice.gov.uk/cosso/%s"
  DEEPLINK_BASE_URL                 = "https://ndelius.mis-dev.probation.service.justice.gov.uk/NDelius-war/delius/JSP/deeplink.xhtml"
  DMS_HOST                          = "hmpps-delius-alfresco-dev.internal-non-prod.cloud-platform.service.justice.gov.uk"
  DMS_OFFICE_URI_HOST               = "hmpps-delius-alfresco-dev.internal-non-prod.cloud-platform.service.justice.gov.uk"
  DMS_OFFICE_URI_PORT               = "443"
  DMS_PORT                          = "443"
  DMS_PROTOCOL                      = "https"
  EIS_USER_CONTEXT                  = "cn=EISUsers,ou=Users,dc=moj,dc=com"
  ELASTICSEARCH_URL                 = "https://probation-search-dev.hmpps.service.justice.gov.uk/delius"
  GDPR_URL                          = "https://delius-gdpr-ui-dev.hmpps.service.justice.gov.uk/gdpr/ui/"
  JAVA_TOOL_OPTIONS                 = "-XX:-UseBASE64Intrinsics"
  JDBC_CONNECTION_POOL_MAX_CAPACITY = "100"
  JDBC_CONNECTION_POOL_MIN_CAPACITY = "50"
  JDBC_URL                          = "jdbc:oracle:thin:@(DESCRIPTION=(LOAD_BALANCE=OFF)(FAILOVER=ON)(CONNECT_TIMEOUT=10)(RETRY_COUNT=3)(ADDRESS_LIST=(ADDRESS=(PROTOCOL=tcp)(HOST=delius-core-dev-db-1.hmpps-development.modernisation-platform.internal)(PORT=1521))(ADDRESS=(PROTOCOL=tcp)(HOST=delius-core-dev-db-2.hmpps-development.modernisation-platform.internal)(PORT=1521))(ADDRESS=(PROTOCOL=tcp)(HOST=delius-core-dev-db-3.hmpps-development.modernisation-platform.internal)(PORT=1521)))(CONNECT_DATA=(SERVICE_NAME=DMDNDA_TAF)))"
  JDBC_USERNAME                     = "delius_pool"
  LDAP_HOST                         = "ldap.dev.delius-core.hmpps-development.modernisation-platform.service.justice.gov.uk"
  LDAP_PRINCIPAL                    = "cn=admin,dc=moj,dc=com"
  LOG_LEVEL_NDELIUS                 = "DEBUG"
  MERGE_API_URL                     = "https://delius-merge-api-dev.hmpps.service.justice.gov.uk/merge/api/"
  MERGE_OAUTH_URL                   = "https://delius-user-management-dev.hmpps.service.justice.gov.uk/umt/"
  MERGE_URL                         = "https://delius-merge-ui-dev.hmpps.service.justice.gov.uk/merge/ui/"
  NDELIUS_CLIENT_ID                 = "NDelius"
  OAUTH_CALLBACK_URL                = "https://ndelius.mis-dev.probation.service.justice.gov.uk/NDelius-war/delius/JSP/auth/token.jsp"
  OAUTH_CLIENT_ID                   = "delius-ui"
  OAUTH_DEFAULT_SCOPE               = "delius"
  OAUTH_LOGIN_ENABLED               = "false"
  OAUTH_LOGIN_NAME                  = ""
  OAUTH_TOKEN_VERIFICATION_URL      = "https://token-verification-api-dev.prison.service.justice.gov.uk/token/verify"
  OAUTH_URL                         = "https://sign-in-dev.hmpps.service.justice.gov.uk/auth"
  OFFENDER_SEARCH_API_URL           = "https://probation-offender-search-dev.hmpps.service.justice.gov.uk"
  PASSWORD_RESET_URL                = "https://pwm.dev.delius-core.hmpps-development.modernisation-platform.service.justice.gov.uk/public/forgottenpassword"
  PDFCREATION_TEMPLATES             = "shortFormatPreSentenceReport|paroleParom1Report|oralReport"
  PDFCREATION_URL                   = "https://ndelius-new-tech-dev.hmpps.service.justice.gov.uk/newTech"
  PREPARE_CASE_FOR_SENTENCE_URL     = "https://prepare-a-case-dev.apps.live-1.cloud-platform.service.justice.gov.uk"
  PSR_SERVICE_URL                   = "https://pre-sentence-service-dev.hmpps.service.justice.gov.uk/api/v1/report"
  PSR_UI_URL_FORMAT                 = "https://pre-sentence-service-dev.hmpps.service.justice.gov.uk/psr/%s"
  SUICIDE_RISK_API_URL              = "https://suicide-risk-form-api-dev.hmpps.service.justice.gov.uk"
  SUICIDE_RISK_UI_URL_FORMAT        = "https://suicide-risk-form-dev.hmpps.service.justice.gov.uk/suicide-risk/%s"
  TRAINING_MODE_APP_NAME            = "National Delius - TEST USE ONLY"
  TZ                                = "Europe/London"
  USERMANAGEMENT_URL                = "https://delius-user-management-dev.hmpps.service.justice.gov.uk/umt/"
  USER_CONTEXT                      = "ou=Users,dc=moj,dc=com"
  USER_MEM_ARGS                     = "-XX:MaxRAMPercentage=75.0"
}