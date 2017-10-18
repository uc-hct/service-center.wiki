<!-- TOC depthFrom:1 depthTo:6 withLinks:1 updateOnSave:1 orderedList:0 -->

- [Resources](#resources)
- [Functionalities](#functionalities)
	- [Publishing](#publishing)
	- [Retrieving](#retrieving)
	- [Required Data Structure](#required-data-structure)
	- [Unsupported features](#unsupported-features)
- [Implementation sequence](#implementation-sequence)
	- [Publication Request](#publication-request)
	- [Retrieving Request](#retrieving-request)

<!-- /TOC -->

# Resources

- Java-Chassis-SDK
- Pact-JVM
- [Pact-JVM-demo](https://gitlab.com/huawei-champaign/pact-jvm-demo)


# Functionalities

Following the [Pact-JVM-demo](https://gitlab.com/huawei-champaign/pact-jvm-demo) steps,
the demo consists of a consumer, dubbed
[BMI-webapp](https://gitlab.com/cse-pact/ServiceComb-Java-Chassis/tree/master/samples/bmi/webapp),
and provider [BMI-calculator](https://gitlab.com/cse-pact/ServiceComb-Java-Chassis/tree/master/samples/bmi/calculator).


Using Pact-JVM, the consumer publishes a pact, then retrieves it for testing.
Similarly, the provider retrieves the pact.


## Publishing

Pacts are published by making a `PUT` request to the path `/pacts/provider/PROVIDER/consumer/CONSUMER/version/CONSUMER_VERSION_NUMBER` with the pact json document as the body.

**For example:**

```shell
curl -v -XPUT \-H "Content-Type: application/json" \
-d@spec/pacts/a_consumer-a_provider.json \
http://your-pact-broker/pacts/provider/A%20Provider/consumer/A%20Consumer/version/1.0.0

```

## Retrieving

The following `URL` will return the latest pact between a specified consumer and provider. It is not necessarily the URL you should use for retrieving the pact to verify.

`http://your-pact-broker/pacts/provider/PROVIDER/consumer/CONSUMER/latest`

The latest endpoint returns the latest pact, regardless of `tags`. If you want to use tagging to enable you to effectively make "feature branch pacts".
To retrieve the latest pact without any tags, use:

`http://your-pact-broker/pacts/provider/PROVIDER/consumer/CONSUMER/latest-untagged`


**Latest pacts for a provider**

`http://your-pact-broker/pacts/provider/PROVIDER/latest`


**All latest pacts**

`http://your-pact-broker/pacts/latest`


## Required Data Structure

**Participants**

| FieldName   | Type       | Required | Origin                      |
|:----------- |:----------:|:--------:|-----------------------------|
| id           | String    | &#8730;  | Auto                        |
| AppId        | String    | &#8730;  | extracted URL (`service_id`)|
| serviceName  | String    | &#8730;  | extracted URL (`service_id`)|
| created_at   | timestamp | &#8730;  | Auto                        |


**Pacts struct**

| FieldName   | Type      |  Required  | Origin                    |
|:----------- |:---------:|:----------:|---------------------------|
| id          | String    | &#8730;    | Auto                      |
| provider_id | String    | &#8730;    | reference `participant_id`|
| consumer_id | String    | &#8730;    | reference `participant_id`|
| content     | String    | X          | pact_content              |
| created_at  | timestamp | &#8730;    | Auto                      |
| updated_at  | timestamp | &#8730;    | Auto                      |


The full data structure is described in [data-structure page](data-structure)


## Unsupported features


This demo will not handle the following:

- versions: consumer version is not parsed.
- Tags
- Labels
- Verification

# Implementation sequence

## Publication Request

Consumer publishes the pact as follows:

`http://your-pact-broker/pacts/provider/PROVIDER-SERVICE_ID/consumer/CONSUMER-SERVICE_ID/latest`

1. The server extracts the `service-Id`s for both consumer and provider.
2. the server uses the `service-Id`s to get the `App-ID` and `serviceName`.
3. Server queries the participants entries to check if the participants already exist.
    - if not: new entries are added and id is generated for them.
    - if they exist: we get their id.
4. Using the participants IDs, the server check the pacts entries:
    - if exist: the content field will be updated.
    - if not exist: a new entry will be added to the pact table.

This implementation ensures that the pact will not be bound to a specific
microservice version.

## Retrieving Request


**1-Consumer retrieves the pact as follows:**

`http://your-pact-broker/pacts/provider/PROVIDER-SERVICE_ID/consumer/CONSUMER-SERVICE_ID/latest`

1. The server extracts the `service-Ids` for both consumer and provider.
2. the server uses the `service-Ids` to get the `App-ID` and `serviceName`.
3. Server queries the participants entries to check if the participants already exist.
    - if not: return `empty`.
    - if they exist: we get their id.
4. Using the participants IDs, the server check the pacts entries:
    - if exist: return the content field.
    - if not exist: return empty.

**2-Provider retrieves the pact as follows:**

`http://your-pact-broker/pacts/provider/PROVIDER-SERVICE_ID/latest`

1. The server extracts the `service-Id` of the provider.
2. the server uses the `service-Id` to get the `App-ID` and `serviceName`.
3. Server queries the participants entries to check if the participant already exists.
    - if not: return `empty`.
    - if they exist: get their id.
4. Using the participant ID, the server check the pacts entries:
    - if exist: return array of content fields.
    - if not exist: return empty.

**3-Get all latest pacts**

`http://your-pact-broker/pacts/latest`

return all entries in the pacts table.
