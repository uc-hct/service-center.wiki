<!-- TOC depthFrom:1 depthTo:6 withLinks:1 updateOnSave:1 orderedList:0 -->

- [Create dependencies](#create-dependencies)
- [I. Unique Identification](#i-unique-identification)
	- [I.1. PactBroker Microservice ID](#i1-pactbroker-microservice-id)
	- [I.2. SC Identification Flow](#i2-sc-identification-flow)
	- [I.3. Mapping Unique Identification](#i3-mapping-unique-identification)
		- [A: Force constraints on serviceName](#a-force-constraints-on-servicename)
		- [B: Add AppID to the Pact-Interactions](#b-add-appid-to-the-pact-interactions)
		- [C: Add field to Publish/Retrieve Headers](#c-add-field-to-publishretrieve-headers)
		- [D: Replace serviceName Using serviceId](#d-replace-servicename-using-serviceid)
- [II. Enabling Pipeline](#ii-enabling-pipeline)
- [III. Defining Dependencies](#iii-defining-dependencies)
- [IV. Labeling Microservices](#iv-labeling-microservices)
- [V. Defining Webhooks](#v-defining-webhooks)
- [Appendix](#appendix)
	- [A.1. Pending Questions](#a1-pending-questions)

<!-- /TOC -->


There are main differences between PACT and SC dependencies. PACT is based on consumer
driven contracts specifying only version and tags on consumer side. The consumer team is
not concerned with the Provider's version. In order to prevent breaking the builds, PACT
relies on `tags`.

On the other hand, SC's dependency is a runtime property between two microservices


```shell
# Create dependencies
curl -X put "HostName/registry/v3/dependencies"
```

```json
{
  "dependencies" : [
    {
      "consumer" : {
        "appId"       : "string",
        "serviceName" : "string",
        "version"     : "string",
        "stage"       : "string"        
      },
      "providers" : [
        {
          "appId"       : "string",
          "serviceName" : "string",
          "version"     : "string",
          "stage"       : "string"
        }
      ]
    }
  ]
}
```



# I. Unique Identification

## I.1. PactBroker Microservice ID

As described in details in [Terminologies](pactbroker-terminologies) page, PactBroker
represents each microservice as "_Pacticipant_" - a party that participates in a pact
(ie. a Consumer or a Provider). The each participant has a unique `String` name.
The name is based on the URL components used to publish the pact
(ie. `/pacts/provider/$PROVIDER_NAME/consumer/$CONSUMER_NAME/version/$CONSUMER_VERSION`)

## I.2. SC Identification Flow


The `microservice` key is composed of:
- String tenant;
- String appId;
- String serviceName;
- String version;
- String stage; (i.e., `dev|test|acceptance|prod`)


**Step 1: Create Microservice**

Before registering a micro service instance, you need to create service static
information, and then register the microservice instance according to the `serviceId`.
This latter field is associated with `static` information, and one service corresponds to
multiple instances.

Required fields to create a microservice:
- AppID
- serviceName (i.e., `UP|DOWN|STARTING|OUTOFSERVICE`)
- version

The SC responds with JSON message containing the `serviceId` which is _static field_

<span style="color:red"> **`Todo: T0-Does changing version requires calling "create" to generate a new "serviceId"?`**</span>

**Step 2: Register Microservice**

After creating the microservice, it should be registered. The sequence of registration is
best described in
[MicroserviceRegisterTask source code](https://github.com/ServiceComb/ServiceComb-Java-Chassis/blob/054519abd581709c08cb21cf28251dcf60eaf1e2/service-registry/src/main/java/io/servicecomb/serviceregistry/task/MicroserviceRegisterTask.java#L56).
First, we inquiry the registration of the microservice using the following required
three fields:
- serviceName
- version
- AppID

There are two different cases for the response:
1. If the service was already registered before: the SC returns the `serviceId` associated with the microservice.
2. If the response is `null` then we need to send a `registrationRequest` which returns the newly created `serviceId`.

RegistrationRequest requires one more field: `status`

**Step 3: Setting Microservice Instance**

Following microservice registration, the default instance of the  gets also set by
assigning the same `serviceId`. The details of the steps are in
[MicroserviceRegisterTask source code](https://github.com/ServiceComb/ServiceComb-Java-Chassis/blob/054519abd581709c08cb21cf28251dcf60eaf1e2/service-registry/src/main/java/io/servicecomb/serviceregistry/task/MicroserviceRegisterTask.java#L99)

**Step 4: Register Microservice Schema**

Then schemas of microservice get registered using
[registerSchemas](https://github.com/ServiceComb/ServiceComb-Java-Chassis/blob/054519abd581709c08cb21cf28251dcf60eaf1e2/service-registry/src/main/java/io/servicecomb/serviceregistry/task/MicroserviceRegisterTask.java#L137) ....

<span style="color:red"> **`Todo: T1-What is the purpose of microservice schema?`**</span>


**Step 5: Registering Microservice Instance**

A client SDK task runs to register the instance. While `serviceId` is used as URL path
(i.e., `/registry/v3/microservices/{serviceId}/instances`), the JSON body requires the
following fields:
- hostName
- stage
- status

The `stage` as of
[commit # 054519a](https://github.com/ServiceComb/ServiceComb-Java-Chassis/commit/0caa712e58eba9192d0509ba1a90398262c41e5d)
(dated Sep 22nd), `stage` gets a default value `prod` that is
[hardcoded](https://github.com/ServiceComb/ServiceComb-Java-Chassis/blob/054519abd581709c08cb21cf28251dcf60eaf1e2/service-registry/src/main/java/io/servicecomb/serviceregistry/api/registry/MicroserviceInstance.java#L147)
during the creation of the `instance` object; while the status is set to `UP` during
[the initialization](https://github.com/ServiceComb/ServiceComb-Java-Chassis/blob/054519abd581709c08cb21cf28251dcf60eaf1e2/service-registry/src/main/java/io/servicecomb/serviceregistry/api/registry/MicroserviceInstance.java#L49)

The server responds with `instanceId`
<span style="color:red">**`Todo: T2-Is instance.instanceId a static field?`**</span>

## I.3. Mapping Unique Identification

<span style="color:red">**`Todo: T3-Is it possible to have inter-app interactions between microservices?`**</span>


Based on the documentation, a Pact has to be attached to microservices based on the
static fields. `version`
The SC model does not use `serviceName` as unique identifier for a service.
Thus, the standard [publish/retrieving](pactbroker-terminologies) won't apply for SC.



### A: Force constraints on serviceName

This approach entails that we modify SC to put a `constraint` on the `serviceName` to
be _a unique String_. This requires that during the creation of a microservice, SC first
verifies that the `serviceName` has not been used before regardless of the `AppID` the
microservice belongs to.

**Pros**

- It will converge the dependency model in CSE toward Pact-standards.
- The `AppID` won't be needed as identifier reducing the complexity of the keys and the
messages. It is needed only as a reference to application (if any).

**Cons**

- We need to get the approval of PaaS team.
- Changing identifier key is a major change that requires a series of changes in
source code.


### B: Add AppID to the Pact-Interactions

This approach entails that the `AppID` is added to the pact request header.
The developer building the pact needs to specify `AppID` in the pact fields.
The Pact file would look like this:

```json
{
  "provider": {
    "name"  : "Animal-Service",
    "AppId" : "AppA"
  },
  "consumer": {
    "name"  : "Zoo App",
    "AppId" : "AppB"
  },
  "interactions": [
    {}
  ]
}

```

Similarly we can add the extra fields as part of the meta-data as follows:

```json
{
  "provider": {
    "name"  : "Animal-Service"
  },
  "consumer": {
    "name"  : "Zoo App"
  },
  "interactions": [
    {}
  ],
  "metadata": {
    "pact-specification": {
      "version": "3.0.0"
    },
    "pact-jvm": {
      "version": "3.5.3"
    },
    "provider": {
      "AppId" : "AppA",
      "version" : "1.0.1"      
    },
    "consumer": {
      "AppId" : "AppB",
      "version" : "2.0.1"      
    }
  }
}

```

**Pros**

The pact file contains the ID of the consumer/provider, which makes it self-explanatory
for human interpretation.

**Cons**

This modifications violates the principle of PACT. The idea is to avoid relying on the
file content to build the relationship. Instead, the API (i.e., `URL`) should hold the
required IDs for provider and consumer.

Therefore, we would need to create our own Pact Sdks to extract these fields; hence, we
cannot use existing libraries such as `Pact-JVM`.


### C: Add field to Publish/Retrieve Headers

This approach entails that we add an http header whenever we `Publish/Retrieve` a pact.

**Example Publishing with extra Header**

Consider the [Pact-JVM consumer demo test](https://gitlab.com/huawei-champaign/pact-jvm-demo/blob/master/comments/src/test/java/com/huawei/comments/ProductProviderTest.java#L118),
the code would look like the following:

```java
@Test
@PactVerification("ProductCommentPact")
public void runTest() {

  final RestTemplate call = new RestTemplate();
  final Product expectedResponse = new Product();

  HttpHeaders headers = new HttpHeaders();
  // add extra-headers
  headers.add("provide-appId", "App-A");
  headers.add("provider-version", "1.0.1");  
  headers.add("consumer-appId", "App-B");
  headers.add("consumer-version", "1.2.1");

  List<String> headerValues =
      Arrays.asList(MediaType.TEXT_HTML_VALUE,
                    MediaType.APPLICATION_XML_VALUE,
                    MediaType.APPLICATION_XHTML_XML_VALUE);
  headers.add(HttpHeaders.ACCEPT, String.join(";", headerValues));
  headers.setContentType(MediaType.APPLICATION_JSON_UTF8);

  // request product with ID (1)
  String urlow = productProviderRule.getUrl() + "/product/show/" + Product_ID_Value;
  ParameterizedTypeReference<Product> responseType =
      new ParameterizedTypeReference<Product>() {};
  HttpEntity<String> entity = new HttpEntity<String>("parameters", headers);
  final Product forEntity = call.exchange(urlow, HttpMethod.GET, entity,
                                          responseType).getBody();

  //..remaining test code
}
```

**Pros**

No Changes are required to SC.

**Cons**

- Developer has to add the extra headers to all his test cases and SDKs communicating with the broker.
- It will be necessary to modify several PACT libraries. Let's consider Consider the [Pact-JVM provider demo test](https://gitlab.com/huawei-champaign/pact-jvm-demo/blob/master/product-provider/src/test/java/com/huawei/productprovider/PactTests.java#L25), the http-headers are not accessible to the developer because `Pact-JVM` library automatically construct requests to the broker. Therefore, it will be necessary to rewrite Pact libraries from scrach to parse the http-extra-headers.

### D: Replace serviceName Using serviceId

This approach entails that we use the `serviceId` as a unique identifier to
publish/retrieve the pacts. This can be implemented as part of the `Java-Chassis-SDK` as
follows:
send a request to the SC to get the serviceId of the microservice.
Use the serviceId as consumer/provider names.

**Example Using serviceId in Publishing**

Consider the [Pact-JVM consumer demo test](https://gitlab.com/huawei-champaign/pact-jvm-demo/blob/master/comments/src/test/java/com/huawei/comments/ProductProviderTest.java#L61),

```java
// Use a property or injection to get the serviceIds
@Pact(provider = "ProductServiceID", consumer = "ConsumerServiceID")
public RequestResponsePact createFragment(PactDslWithProvider builder) {
  // remaining body
}

```

**Pros**

- The URL follows the standard PACT format.
- No modifications are required to PACT libraries.


**Cons**

- The version becomes redundant since `version` can be retrieved using the `serviceId`
- serviceId depends on the `version` of the microservice. This implies that the
pact may cause confusion having `serviceId` that does not map to the right consumer
`version`. A work around is to use the `serviceId` just to pull the microservice without
using the `version` information. Instead, pact version is
specified using the standard `PACT URL` format.


# II. Enabling Pipeline

**Stage (SC) Vs. Tags (PactBroker)**


As described in [PactBroker Terminologies](pactbroker-terminologies), PACT uses `tags` to
decouple the release cycles ensuring compatibility between participants versions.

Similarly, SC uses `stage` for the same purpose. The `stage` as of
[commit # 054519a](https://github.com/ServiceComb/ServiceComb-Java-Chassis/commit/0caa712e58eba9192d0509ba1a90398262c41e5d)
(dated Sep 22nd), `stage` gets a default value `prod`. The SDK does not provide a way to
configure different stages.


<span style="color:red">**`Todo: T4.How to define microservices in different stages?`**</span>

<span style="color:red">**`Todo: T5.Are we allowed to change the java-sdk to configure stages?`**</span>

In both cases, SC should provide also a URL to aassign pacts to stages

```shell
/pacticipants/Foo/versions/2.3.0/tags/prod
```

# III. Defining Dependencies

<span style="color:red">**`Todo: T6.It was mentioned before that Pact-JVM runs successfully on CSE. Which version of Pact library did they use with CSE?`**</span>

<span style="color:red">**`Todo: T7.What is "Rules" used for?`**</span>


# IV. Labeling Microservices

**Tags (SC) Vs. Labels (PactBroker)**

SC allows tagging microservices by posting `tag`:

```shell
curl -X post "HOST_NAME/registry/v3/microservices/{serviceId}/tags"
curl -X get "HOST_NAME/registry/v3/microservices/{serviceId}/tags"
```

PactBroker uses `label` as follows:
```shell
curl -X post "http://pact-broker/pacticipants/PARTICIPANT_NAME/labels/LABEL_NAME"
curl -X get "http://pact-broker/pacticipants/label/LABEL_NAME"
```

So far, the SDK does not provide an interface to retrieve all microservices assigned to a
specific tag. Therefore, in addition to map the `URLs` we need to add this functionality
to SC.

# V. Defining Webhooks

# Appendix
## A.1. Pending Questions
- [ ] **T0**. Does changing version requires calling `create` to generate a new
`serviceId`?
- [ ] **T1**. What is the purpose of microservice schema?
- [ ] **T2**. Is `instance.instanceId` a static field?
- [ ] **T3**. Is it possible to have inter-app interactions between microservices?
- [ ] **T4**. How to define microservices in different stages?
- [ ] **T5**. Are we allowed to change the java-sdk to configure stages?
- [ ] **T6**. It was mentioned before that `Pact-JVM` runs successfully on CSE.
Which version of Pact library did they use with CSE?
- [ ] **T7**. What is `Rules` used for?
