*** Settings ***
Resource   ../resources/GlobalVariables.robot
Documentation    To get Authorization token.
Suite Setup  Create Session  authtokenURL  ${authtokenURL}
${tokenURL}  /sso-api/auth/token
${URI}  /sso-api/v1/token
Library email.py

*** Variable ***

${URI}  /sso-api/v1/token
${URI1}  /sso-api/auth/renewtoken
${URI2}  /modelregistry/v1/ping
${grantType}  password
${scope}  openid
${authtokenURL}  https://qa-api.sso.moodysanalytics.net
${CAP_URL}  https://qa-api.cap.moodysanalytics.net
${clientId}  _DkGikdVhgTof8vSZNOdIfF9JZEa
${clientSecret}  AjniSzQVn2N6KgIfUg_j0oAug5ca
@{VERSIONS}=       0  1  2  3  4  5  6  7  8  9
${versionName}  v1
${name1}  Cross tenant model
${name2}  Model Hello World 7
${name 3}  Model Hello World 5
${name 4}  Model Hello World Interactive
${name 5}  Commercial Mortgage Metrics REIS
${name 6}  batchRunStatus
${runID}  1141658
*** Test Cases ***
Get auth token from user login flow with all value( username , password , granttype, scope , client id, client secret)
   [Tags]  Critical
   [Documentation]  - to login user and get auth token
   ${header}=  Create dictionary  Content-Type=application/x-www-form-urlencoded  Accept=application/json
   ${data}=  Create Dictionary  username=${user}  password=${password}  grant_type=${grantType}  scope=${scope}
   ${resp}=  When Post Request  authtokenURL  ${URI}  data=${data}  headers=${header}
   ${v1tokenMaAuthallValue}=  Get From Dictionary  ${resp.json()}  id_token
   ${token} =  Catenate  Bearer  ${v1tokenMaAuthallValue}
   Set Global Variable  ${token}
   Then Status code OK should be returned  ${resp}

*** Test Cases ***
Alex can get ping details
  [Tags]  Critical
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/ping  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

*** Test Cases ***
Alex can get pingdb details
  [Tags]  Critical
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/pingdb  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

*** Test Cases ***
Alex can get list of all the models related to a tenant
  [Tags]  Critical
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

*** Test Cases ***

Alex can Create a New Model for same tenant user
  [Tags]   POST
  Create Session      cap    ${CAP_URL}
  ${json_string} =  Get File  ${dataPath}/ModelVersion/create_model.json

  ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

  ${resp}=  Post Request        cap    /modelregistry/v1/models   data=${json_string}  headers=${headers1}
  Should Be Equal As Strings  ${resp.status_code}  201
  Dictionary Should Contain Key
           ...                ${resp.json()}       _id
         Log                  ${resp.json()["name"]}
         ${name}    set variable    ${resp.json()["name"]}
         Set Global Variable      ${name}

*** Test Cases ***

Ryan can Get Requests (Returns list of existing models that satisfy search criteria)
     [Tags]  GET
     Create Session  cap  ${CAP_URL}
     ${headers1}=  Create Dictionary   Authorization   ${token}
     ${resp}=  Get Request  cap  /modelregistry/v1/models  headers=${headers1}
     Should Be Equal As Strings  ${resp.status_code}  200
     Log    ${resp.content}

*** Test Cases ***

Ryan can Get Requests by name after Create of a model
    [Tags]  GET
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

*** Test Cases ***

Ryan can Create a New Model Version using Model administrator
    [Tags]   POST
    Create Session      cap    ${CAP_URL}
    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}
        ${json_string} =  Get File  ${dataPath}/ModelVersion/create_model_version.json
        ${resp}=
        ...  Post Request        cap    /modelregistry/v1/models/${name}/versions   data=${json_string}  headers=${headers1}
        Should Be Equal As Strings
        ...               ${resp.status_code}  201
        Dictionary Should Contain Key
        ...                ${resp.json()}       _id
        Log                  ${resp.json()["name"]}

*** Test Cases ***

Ryan can Get Requests (Returns list of existing model versions that satisfy search criteria)
      [Tags]  GET
      Create Session  cap  ${CAP_URL}
      ${headers1}=  Create Dictionary   Authorization   ${token}
      ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}/versions  headers=${headers1}
      Should Be Equal As Strings  ${resp.status_code}  200
      Log    ${resp.content}

*** Test Cases ***

Ryan can Get Requests by ID after Model Version Create using Model administrator user
    [Tags]  GET
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
        ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}/versions/${versionName}  headers=${headers1}
        Should Be Equal As Strings  ${resp.status_code}  200
        Log    ${resp.content}

*** Test Cases ***

Ryan can Update Model Version using model administrtor
    [Tags]  PUT
    Create Session      cap    ${CAP_URL}
    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}
    ${json_string} =  Get File  ${dataPath}/ModelVersion/update_model_version.json
        ${resp}=
        ...  Put Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}  data=${json_string}  headers=${headers1}
        Log  ${resp}
        Should Be Equal As Strings
        ...               ${resp.status_code}  200
        Log                  ${resp.json()["name"]}

*** Test Cases ***

Ryan can Get Requests by ID After Update of a model
    [Tags]  GET
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary  Authorization   ${token}
        ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}/versions/${versionName}  headers=${headers1}
        Should Be Equal As Strings  ${resp.status_code}  200
        Log    ${resp.content}

*** Test Cases ***

Ryan can Delete Model Version that was created
    [Tags]  DELETE
    Create Session      cap    ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
        ${resp}=
        ...  Delete Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}  headers=${headers1}
        Should Be Equal As Strings
        ...               ${resp.status_code}  204

*** Test Cases ***

Ryan can Delete Model
  [Tags]  DELETE
  Create Session      cap    ${CAP_URL}
  ${headers1}=  Create Dictionary   Authorization   ${token}

  ${resp}=
    ...  Delete Request        cap    /modelregistry/v1/models/${name}  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  204

*** Test Cases ***

Alex Create a New Model
  [Tags]   Smoke
  Create Session      cap    ${CAP_URL}
  ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_model.json
  ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

  ${resp}=
    ...  Post Request        cap    /modelregistry/v1/models   data=${json_string}  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  201
         Dictionary Should Contain Key
           ...                ${resp.json()}       _id
         Log                  ${resp.json()["name"]}
         ${name}    set variable    ${resp.json()["name"]}
         Set Global Variable      ${name}

*** Test Cases ***

Alex Create a New Model Version
   [Tags]   Smoke
   Create Session      cap    ${CAP_URL}
   ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_model_version.json

   ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

   ${resp}=
     ...  Post Request        cap    /modelregistry/v1/models/${name}/versions   data=${json_string}  headers=${headers1}
          Should Be Equal As Strings
            ...               ${resp.status_code}  201
          Dictionary Should Contain Key
            ...                ${resp.json()}       _id
          Log                  ${resp.json()["name"]}
          ${versionName}    set variable    ${resp.json()["name"]}
          Set Global Variable      ${versionName}

*** Test Cases ***

Alex Create a New Next Gen Model Execution Settings for Model administrator role with already existing settings
   [Tags]   Smoke
   Create Session      cap    ${CAP_URL}
   ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_next_gen_model_execution_settings.json

   ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

   ${resp}=
     ...  Post Request        cap    /modelregistry/v1/models/${name1}/versions/${versionName}/executionSettings   data=${json_string}  headers=${headers1}
          Should Be Equal As Strings
            ...               ${resp.status_code}  409
          Log                  ${resp.json()}

*** Test Cases ***

Alex Create a New Next Gen Model Execution Settings for Model administrator role with no model present in QA
   [Tags]   Smoke
   Create Session      cap    ${CAP_URL}
   ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_next_gen_model_execution_settings.json

   ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

   ${resp}=
     ...  Post Request        cap    /modelregistry/v1/models/${name2}/versions/${versionName}/executionSettings   data=${json_string}  headers=${headers1}
          Should Be Equal As Strings
            ...               ${resp.status_code}  404
          Log                  ${resp.json()}

*** Test Cases ***

Ryan Create a New Next Gen Model Execution Settings for Model administrator role with model present in QA and no execution setting
   [Tags]   Smoke
   Create Session      cap    ${CAP_URL}
   ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_next_gen_model_execution_settings.json

   ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

   ${resp}=
     ...  Post Request        cap    /modelregistry/v1/models/${name3}/versions/${versionName}/executionSettings   data=${json_string}  headers=${headers1}
          Should Be Equal As Strings
            ...               ${resp.status_code}  201
          Dictionary Should Contain Key
            ...                ${resp.json()}       _id
          Log                  ${resp.json()}


Ryan Get Requests by ID after Next Gen Model Execution Setting Create
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name3}/versions/${versionName}/executionSettings  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}


Ryan Update Next Gen Model Execution Settings
   [Tags]  Smoke
   Create Session      cap    ${CAP_URL}
   ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/update_next_gen_model_execution_settings.json
   ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}
   ${resp}=
     ...  Put Request        cap    /modelregistry/v1/models/${name3}/versions/${versionName}/executionSettings  data=${json_string}  headers=${headers1}
          Log  ${resp}
          Should Be Equal As Strings
            ...               ${resp.status_code}  200
          Log                  ${resp.json()}


Ryan Get Requests by ID after Next Gen Model Execution Setting Update
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name3}/versions/${versionName}/executionSettings  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}


#Tear-Down
Ryan can Delete Next Gen Model Execution Settings
  [Tags]  Smoke
  Create Session      cap    ${CAP_URL}
  ${headers1}=  Create Dictionary   Authorization   ${token}

  ${resp}=
    ...  Delete Request        cap    /modelregistry/v1/models/${name3}/versions/${versionName}/executionSettings  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  204

Ryan Create a New Anywhere Model Execution Settings
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/create_anywhere_model_execution_settings.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}/executionSettings     data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  201
           Dictionary Should Contain Key
             ...                ${resp.json()}       _id
           Log                  ${resp.json()}


Ryan Get Requests by ID after Anywhere Model Execution Setting Create
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}/versions/${versionName}/executionSettings  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}


Ryan Update Anywhere Model Execution Settings
    [Tags]  Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/update_anywhere_model_execution_settings.json
    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Put Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}/executionSettings  data=${json_string}     headers=${headers1}
           Log  ${resp}
           Should Be Equal As Strings
             ...               ${resp.status_code}  200
           Log                  ${resp.json()}


Ryan Get Requests by ID after Anywhere Model Execution Setting Update
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name}/versions/${versionName}/executionSettings  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}


Ryan Delete Anywhere Model Execution Settings
   [Tags]  Smoke
   Create Session      cap    ${CAP_URL}
   ${headers1}=  Create Dictionary   Authorization   ${token}

   ${resp}=
     ...  Delete Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}/executionSettings    headers=${headers1}
          Should Be Equal As Strings
            ...               ${resp.status_code}  204


Ryan Delete Model Version
  [Tags]  Smoke
  Create Session      cap    ${CAP_URL}
  ${headers1}=  Create Dictionary   Authorization   ${token}

  ${resp}=
    ...  Delete Request        cap    /modelregistry/v1/models/${name}/versions/${versionName}  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  204


Ryan Delete Model
  [Tags]  Smoke
  Create Session      cap    ${CAP_URL}
  ${headers1}=  Create Dictionary   Authorization   ${token}

  ${resp}=
    ...  Delete Request        cap    /modelregistry/v1/models/${name}  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  204

Ryan Can run interactive model by passing corrrect model name and version
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/InteractiveRun.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/${name 4}/versions/${versionName}/runs    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  201
           Log                  ${resp.json()}

Ryan Cannot run interactive model by passing Incorrrect model name and correct version
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/InteractiveRun.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/abc4/versions/${versionName}/runs    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  404
           Log                  ${resp.json()}

Ryan Cannot run interactive model by passing Incorrrect model name and Incorrect version
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/InteractiveRun.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/abc4/versions/${versionName}/runs    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  404
           Log                  ${resp.json()}

Ryan Can run interactive model latest version
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/InteractiveRun.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/${name 4}/runs    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  201
           Log                  ${resp.json()}

Ryan Cannot run interactive model by passing Incorrrect model name and correct version
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/InteractiveRun.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/models/abc4/runs    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  404
           Log                  ${resp.json()}

Ryan can get batch model run by passing correct model name
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name 5}/runs  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

Ryan cannot get batch model run by passing incorrect model name
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/abc7/runs  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  404
    Log    ${resp.content}

Ryan can get batch model run by passing run id
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name 5}/runs/${runId}  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

Ryan can get logs for a specific model and run id
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name 5}/runs/${runId}/logs  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

Ryan can get status for a specific run id
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/models/${name 5}/runs/${runId}/status  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

Ryan gets list of metadata without cross-tenant user
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/metadata  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}

Ryan Cannot create new metadata with model administrator role
    [Tags]   Smoke
    Create Session      cap    ${CAP_URL}
    ${json_string} =  Get File  ${dataPath}/ModelExecutionSettings/Metadata.json

    ${headers1}=  Create Dictionary   Content-Type    application/json   Authorization   ${token}

    ${resp}=
      ...  Post Request        cap    /modelregistry/v1/metadata    data=${json_string}  headers=${headers1}
           Should Be Equal As Strings
             ...               ${resp.status_code}  403
           Log                  ${resp.json()}

Ryan cannot delete metadata with model administrator role
  [Tags]  Smoke
  Create Session      cap    ${CAP_URL}
  ${headers1}=  Create Dictionary   Authorization   ${token}

  ${resp}=
    ...  Delete Request        cap    /modelregistry/v1/metadata/${name 5}  headers=${headers1}
         Should Be Equal As Strings
           ...               ${resp.status_code}  403


Ryan can get metadata details for a specific value
    [Tags]  Smoke
    Create Session  cap  ${CAP_URL}
    ${headers1}=  Create Dictionary   Authorization   ${token}
    ${resp}=  Get Request  cap  /modelregistry/v1/metadata/${name 6}  headers=${headers1}
    Should Be Equal As Strings  ${resp.status_code}  200
    Log    ${resp.content}
