# Adding Version Support

**Participants**

| FieldName   | Type       | Required | Origin                        |
|:----------- |:----------:|:--------:|-------------------------------|
| id           | String    | &#8730;  | Auto                          |
| AppId        | String    | &#8730;  | extracted URL (`service_id`)  |
| serviceName  | String    | &#8730;  | extracted URL (`service_id`)  |
| created_at   | timestamp | &#8730;  | Auto                          |

**Versions**

| FieldName       | Type      | Required  | Origin                 |
|:--------------- |:---------:|:---------:|------------------------|
| id              | String    | &#8730;   | Auto                   |
| number          | String    | &#8730;   | extracted URL          |
| participant_id  | String    | &#8730;   | ref. `participant_id`  |
| created_at      | timestamp | &#8730;   | Auto                   |
| updated_at      | timestamp | &#8730;   | Auto                   |



**Pact Versions**

| FieldName   | Type      | Required  | Origin                |
|:----------- |:---------:|:---------:|-----------------------|
| id          | String    | &#8730;   | Auto                  |
| provider_id | String    | &#8730;   | ref. `participant_id` |
| consumer_id | String    | &#8730;   | ref. `participant_id` |
| content     | String    | X         | pact_content          |
| created_at  | timestamp | &#8730;   | Auto                  |


**Pacts Publications**

| FieldName           | Type      | Required | Origin                   |
|:------------------- |:---------:|:--------:|--------------------------|
| id                  | String    | &#8730;  | Auto                     |
| provider_id         | String    | &#8730;  | ref. `participant_id`    |
| consumer_version_id | String    | &#8730;  | ref. `versions.id`       |
| pact_version_id     | String    | X        | ref. `pact_versions.id`  |
| revision            | Integer   | X        | Auto Inc.                |
| created_at          | timestamp | &#8730;  | Auto                     |


# Adding Tags support

Add one more table `tags`

**Tags**

| FieldName   | Type      | Required | Origin             |
|:----------- |:---------:|:--------:|--------------------|
| name        | String    | &#8730;  | extracted URL      |
| version_id  | String    | &#8730;  | ref. `versions.id` |
| created_at  | timestamp | &#8730;  | Auto               |
| updated_at  | timestamp | &#8730;  | Auto               |
