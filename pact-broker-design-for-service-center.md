## Assumptions
* Providers and consumers are registered with service center and their serviceIds are available to create, publish, and retrieve pacts.
     * Using serviceId instead of {appId, serviceName, version} avoids sending the appId of consumer and provider, and provider version as part of pact header for discovering the service used in the pacts.

## Functionalities
* Pact publish (consumer side)
     * `/pacts/provider/{provider_serviceId}/consumer/{consumer_serviceId}/version/{consumer_version}`
* Pact retrieve (provider side)
     * All latest pacts of a provider: `/pacts/provider/{provider_serviceId}/latest`

## Pact data structures

```
Participant
{
     id: integer
     appId: string
     serviceName: string
}
```
```
PactVersion
{
     id: integer
     version_id: integer
     pact_id: integer
     provider_participant_id: integer
}
```
```
Version
{
     id: integer
     number: string
     participant_id: integer
     order: integer
}
```
```
Pact
{
     id: integer
     consumer_participant_id: integer
     provider_participant_id: integer
     sha: string
     content: string
}
```
```
Tag
{
     name: string
     version_id: integer
}
```

## Algorithms  
### Pact publish

Input: URL (`/pacts/provider/{provider_serviceId}/consumer/{consumer_serviceId}/version/{consumer_version}`), Pact json 

* Retrieve provider and consumer microservices in the service center. If any of them don't exists then error out.
     * `provider: Microservice = getProvider(provider_serviceId)`
     * `consumer: Microservice = getConsumer(consumer_serviceId)`
* Check if the participants exists for provider and consumer using key: `{appId, serviceName}`, otherwise create them.

```
var provider_participant: Participant
if hasParticipant(provider.appId, provider.serviceName) {
     provider_participant = getParticipant(provider.appId, provider.serviceName)
} else {
     provider_participant = createParticipant(provider.appId, provider.serviceName)
}
```
```
var consumer_participant: Participant
if hasParticipant(consumer.appId, consumer.serviceName) {
     consumer_participant = getParticipant(consumer.appId, consumer.serviceName)
} else {
     consumer_participant = createParticipant(consumer.appId, consumer.serviceName)
}
```
* Check if the consumer pact version exists using key: `{number, participant_id}`, otherwise create it.

```
var consumer_version: Version
if hasVersion(consumer.version, consumer_participant.id) {
     consumer_version = getVersion(consumer.version, consumer_participant.id)
} else {
     consumer_version = createVersion(consumer.version, consumer_participant.id)
}
```
* Check if the pact exists using key: `{consumer_participant_id, provider_participant_id, sha}`, otherwise create it.

```
sha := getSHAFromPact()
var pact: Pact
if hasPact(consumer_participant.id, provider_participant.id, sha) {
     pact = getPact(consumer_participant.id, provider_participant.id, sha)
} else {
     pact = createPact(consumer_participant.id, provider_participant.id, sha)
}
```
* Check if the PactVersion exists using key: `{version_id, pact_id}`, otherwise create it.

```
var pactVersion: PactVersion
if !hasPactVersion(consumer_version.id, pact.id) {
     createPactVersion(consumer_version.id, pact.id)
} 
```

### All pact retrieve
Input: URL (`/pacts/provider/{provider_serviceId}/latest`)

* Retrieve provider in the service center. If provider does not exists then error out.
     * `provider: Microservice = getProvider(provider_serviceId)`
* Check if the participant exists for provider using key: `{appId, serviceName}`, otherwise no pacts found.

```
var provider_participant: Participant
if hasParticipant(provider.appId, provider.serviceName) {
     provider_participant = getParticipant(provider.appId, provider.serviceName)
} else {
     // no pacts, return safely
}
```
* Retrieve all PactVersions and filter only those pactversions that have `provider_participant_id == provider_participant.id`.
* Using the `version_id` of the filtered pactversions, query Versions to further filter out only latest pactversions for consumers with more than one pactversions.
* From the remaining pactversions, get the pacts and return pact contents.