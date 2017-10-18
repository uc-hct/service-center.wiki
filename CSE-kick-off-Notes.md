
<!-- MDTOC maxdepth:6 firsth1:1 numbering:0 flatten:0 bullets:1 updateOnSave:1 -->

- [Service APIs](#Service-APIs)   
- [Work Items](#Work-Items)   
- [Implementation Issues](#Implementation-Issues)   
   - [protobuf based development](#protobuf-based-development)   
   - [The different dependencies](#The-different-dependencies)   
      - [PUT](#PUT)   
      - [GET](#GET)   
   - [API address base name issue](#API-address-base-name-issue)   

<!-- /MDTOC -->

I studied the PACT broker's API and ServiceCenter's API, and read some codes
 1. [PactBroker API](https://github.com/pact-foundation/pact_broker/wiki/API-documentation)
 2. [Servicecenter Yaml file](https://github.com/ServiceComb/service-center/blob/master/server/core/swagger/services.yaml)


# Service APIs

If we want to support all features of PACT broker in CSE ServiceCenter, we have to implement all APIs in Pact server in CSE

1. P1. Publishing/Retrieving
1. P2. Pushing/Retrieving verification result P3.
1. Adding/Removing Webhooks
1. P4. Add/RM/Query part participants
1. P5. Query pact version diff

For our minimal scope (Pact based testing can work), we must implement P1/P4. P1 is the directly interface, and P4 are hidden under the hood.

Comparing to CSE current service center
- P1: CSE have dependencies related APIs `/registry/v3/dependencies`, `/registry/v3/microservices/{consumerId}/providers`, `/registry/v3/microservices/{providerId}/consumers`
- But the dependency does not contain contract, and the usage is also slightly different. I will explain it later
- P4: CSE has `create/query/delete service related APIs /registry/v3/microservices/{serviceId}` * Not like PACT broker's publishing retrieving, this APIs must be explicitly invoked to create dependence.

CSE service center have much more APIs, we will not touch those.

# Work Items

Suppose we want to use Go to implement P1/P4 in CSE Service Center, item listed by Sharon is right

-	We have to extend the data structure in CSE service center so that contract ( a json format long string) can be stored in dependencies structure (DependencyMircroService)
	-	Note, my understanding is we don't need change ETCD, because the long string then will be automatically translated into an even long string as value to put into the K-V store.
-	We have to implement `/pacts/provider/PROVIDER-NAME/consumer/CONSUMER-NAME/version/VERSION` restful APIs
	-	Code logic and tests like `github.com/ServiceComb/service-center/server/service/dependency_test.go`

# Implementation Issues

## protobuf based development
--------------------------

CSE service center uses protobuf style development. In order to extend the data structure and API, we have to first extend the pb file (`github.com\ServiceComb\service-center\server\core\proto\services.proto`), then do new code gen, and migrate all API implementations from the original version to the newly generated code. This need some effort.

## The different dependencies


Although PACT and CSE service dependencies are both dependency relationship, the usage of CSE dependencies are different to PACT.

First, CSE dependencies are mainly used at runtime. Services have been registered. PACT is mainly used at development time, we could add pact for services that are not registered

Second, PACT's one is very simple, 1:1 for each contract, 1 consumer, 1 provider, and the contract.

In CSE's dependencies, user can define 1 consumer, multiple providers' dependencies. Please refer the services.yaml and dependency_test.go for the usage.

So suppose, consumer1 are dependent on providerA, providerB. In cse, the dependencies relationship must be set once. But in PACT, the contracts can be added separately, first added consumer1->providerA, later consumer2->providerB.

Then the logic of our version of `/pacts/provider/PROVIDER-NAME/consumer/CONSUMER-NAME/version/VERSION` may be much more complex.

I listed my rough version of the logic to implement for the API after a request is sent


### PUT


1.	Query PROVIDER-NAME with get `/registry/v3/microservices/{serviceId}` If no such services, register this provider with post /registry/v3/microservices One problem here is to register a micro-service needs many info, but here we only has PROVIDER-NAME Note, we don't need to register consumer since CSE supports dependencies with un-registered consumer

2.	Query whether there is dependencies between the PROVIDER-NAME and the CONSUMER-NAME through /registry/v3/microservices/{consumerId}/providers. It will return 1:N dependencies relationship, check there is one dependence between the PROVIDER-NAME and the CONSUMER-NAME If there is Get the corresponding providers, and insert the contract content into it (update the contract if even there is a contract) Then merge the results with the original 1:N dependencies, and put it back If there is NO Create a new dependency between the PROVIDER-NAME and the CONSUMER-NAME with the contract, and merge it with the result to form a 1:(N+1) dependencies, and put it back

### GET

is much simpler, just use `/registry/v3/microservices/{consumerId}/providers` to query, and it will return 1:N relationships, then only return the contract with CONSUMER-NAME -> PROVIDER-NAME relationship.

## API address base name issue


PACT broker uses `/pacts/provider/PROVIDER-NAME/consumer/CONSUMER-NAME/version/VERSION`, base name is pacts CSE service center's base name is /registry/v3/

It's possible CSE people do not want us to have a different base name. maybe they will* either just still use /registry/v3/dependencies add extend the parameters* or create a special one called `/registry/v3/pacts/provider/PROVIDER-NAME/consumer/CONSUMER-NAME/version/VERSION`

In either case, we have to change the PACT's clients, the PACT VM, the maven pact plugin, etc. to fit for the new API address. And if the choice is the 1st, we also need to change the clients to send different restful request's structure.
