<!-- MDTOC maxdepth:6 firsth1:1 numbering:0 flatten:0 bullets:1 updateOnSave:1 -->

- [Workflows](#Workflows)   
   - [Startup](#Startup)   
   - [Consumer-Provider Communications](#Consumer-Provider-Communications)   
- [Running microservice](#Running-microservice)   
- [Resources](#Resources)   

<!-- /MDTOC -->


Service-Center(SC) is a service registry that allows services to register their instance information and to discover providers of a given service.
SC uses `etcd` to store all the information of u-service and its instances. Below is the diagram stating the working principles and flow of SC.

# Workflows

## Startup
Here we assume that u-services are written using [java-chassis](https://github.com/ServiceComb/java-chassis) SDK. So when micro-service boots up then java-chassis SDK does the following list of tasks.

1. Provider registers the u-service to SC if not registered earlier and also register its instance information like its IP and Port on which the instance is running.
2. SC stores the provider information in `etcd`.
3. On consumer's startup, it retrieves the list of all provider instances from SC using the provider's u-service-name.
4. Consumer sdk stores all the information of provider instances in its cache.
5. Consumer sdk creates a web-socket connection to SC to watch all the provider instance
information. If there is any change in the provider then the SDK updates its cache
information.

 ![CSE-Workflow-Startup](resources/architecture/cse_workflow_startup.png)  |  
|--|--
 Fig1. Startup workflow in SC: u-serviceA registers as a provider, while u-serviceB lookups up the provider's information upon starting.|

## Consumer-Provider Communications

Once the bootup is successful then the consumer can communicate with providers
flawlessly. Provider instance regularly sends heartbeat signal every 30 seconds to SC,
if SC does not recieve the heartbeat for particular instance then the information in
 `etcd` expires and the provider instance information is removed.  
Consumer watches the information of provider instances from SC and if there is any change
then the cache is updated.  
When Consumer needs to communicate to Provider then consumer reads endpoints of the
provider instances from cache and do load balancing to communicate to Provider.

![CSE-Workflow-Startup](resources/architecture/cse_workflow_communications.png)  |  
|--|--
Fig2. Diagram illustrating the communication between provider and consumer.|


# Running microservice

See [Mapping SC-ID-section](https://gitlab.com/cse-pact/service-center/wikis/mapping-sc-pactbroker#i2-sc-identification-flow)


# Resources

R1. [ServiceComb ServiceCenter design](https://github.com/ServiceComb/service-center/blob/master/docs/design.md)
