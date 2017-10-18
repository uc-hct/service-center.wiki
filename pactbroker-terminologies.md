<!-- TOC depthFrom:1 depthTo:6 withLinks:1 updateOnSave:1 orderedList:0 -->

- [1. Participants](#1-participants)
	- [resources](#resources)
- [2. Tags](#2-tags)
	- [resources](#resources)
- [3. Publishing and Retrieving Pacts](#3-publishing-and-retrieving-pacts)
	- [Publishing](#publishing)
	- [Retrieving](#retrieving)
	- [resources](#resources)

<!-- /TOC -->
"Pact" is an implementation of "consumer driven contract" testing that allows mocking of
responses in the consumer codebase, and verification of the interactions in the provider
codebase.

**Pact Specification Philosophy**

The Pact matching rules follow
[Postel's Law](http://en.wikipedia.org/wiki/Jon_Postel#Postel.27s_Law).

- Be as strict as we reasonably can with what we send out (requests). We should know and
be able to control exactly what a consumer is sending out. Information should not be
allowed to "leak" silently.
- Be as loose as we reasonably can with what we accept (responses). A provider should be
able to send extra information that this particular consumer does not care about, without
breaking this consumer.
- When writing the matching rules, err on the side of being more strict now, because it
will break fewer things to be looser later, than to get stricter later.


To learn more about Pact Specification,
check [Pact-Specification-repo](https://github.com/pact-foundation/pact-specification)

# 1. Participants

"Pacticipant" - a party that participates in a pact (ie. a Consumer or a Provider).

**Creating pacticipants**

`Participants` are created automatically when a `pact` is published to the pact broker.
The name is based on the URL compontents used to publish the pact
(ie. `/pacts/provider/$PROVIDER_NAME/consumer/$CONSUMER_NAME/version/$CONSUMER_VERSION`),
not on the contents of the `pact`, as the Pact Broker is designed to be agnostic of the
actual pact format as much as possible.

**Deleting pacticipants**

Deleting a `pacticipant` will delete all associated pacts, versions, tags and webhooks.
To delete a `pacticipant`, send a `DELETE` request to the relevant pacticipant URL via
the HAL browser or any other HTTP client.

```shell

$ curl -v -XPUT \-H "Content-Type: application/json" \
-d@spec/pacts/a_consumer-a_provider.json \
http://your-pact-broker/pacts/provider/A%20Provider/consumer/A%20Consumer/version/1.0.0

```

## resources

[participants](https://github.com/pact-foundation/pact_broker/blob/verifications/lib/pact_broker/doc/views/pacticipants.markdown)


# 2. Tags

Pact Broker version `tags` can be used for multiple purposes.

- Tags can be used to enable you to test consumer and provider head and prod versions
against each other. This allows you to decouple the release cycles of your consumer
and provider.
- Tags can be used to enable you to add new interactions without breaking all the builds.


`tag` is actually placed on the `consumer` version resource, not the `pact` itself.
The URL structures, then allow you to retrieve pacts by the tags on their associated
versions.

**Example**


To tag `Foo` consumer version `2.3.0` as the production version, we can do a `PUT` to the
resource `/pacticipants/Foo/versions/2.3.0/tags/prod`. All the pacts associated with
`/pacticipants/Foo/versions/2.3.0` are now considered to be the production pacts. The latest production pact for provider `Bar` can then be retrieved from `/pacts/provider/Bar/consumer/Foo/latest/prod`.

_Retrieving Pacts:_

- `/pacts/provider/PROVIDER/consumer/CONSUMER/latest` will return the latest pact, regardless of tags.
- `/pacts/provider/PROVIDER/consumer/CONSUMER/latest/TAG` will return the latest pact associated with the specified tag.
- `/pacts/provider/PROVIDER/consumer/CONSUMER/latest-untagged` will return the latest pact without any tag

## resources

- [Using tags](https://github.com/pact-foundation/pact_broker/wiki/Using-tags)
- [Backward Compatibility](https://github.com/pact-foundation/pact_broker/wiki/How-to-ensure-backwards-compatibility-by-tagging-pacts)
- [Adding new interactions](https://github.com/pact-foundation/pact_broker/wiki/How-to-add-new-interactions-without-breaking-everything)

# 3. Publishing and Retrieving Pacts

## Publishing

Pacts are published by making a `PUT` request to the path
`/pacts/provider/PROVIDER/consumer/CONSUMER/version/CONSUMER_VERSION_NUMBER`
with the pact `json` document as the body.

```shell
$ curl -X DELETE http://pact-broker/pacticipants/My%20Consumer
```

## Retrieving

**Latest pact for a provider and consumer**

Note that the "latest" pact is determined by inspecting the consumer version number of
the pact according to semantic versioning rules, not by the timestamp.

The following URL will return the latest pact between a specified consumer and provider.
Keep reading however, as it is not necessarily the URL you should use for retrieving the
pact to verify.

`http://your-pact-broker/pacts/provider/PROVIDER/consumer/CONSUMER/latest`
The latest endpoint returns the latest pact, regardless of tags. If you want to use
tagging to enable you to effectively make "feature branch pacts" (RECOMMENDED!), then you
should use one of the following two URLs to retrieve the "latest" pact for verification.

To retrieve the latest pact for a given tag (eg.master, prod or feature-x), use:

`http://your-pact-broker/pacts/provider/PROVIDER/consumer/CONSUMER/latest/TAG`

To retrieve the latest pact without any tags, use:

`http://your-pact-broker/pacts/provider/PROVIDER/consumer/CONSUMER/latest-untagged`

**Latest pacts for a provider**

http://your-pact-broker/pacts/provider/PROVIDER/latest

**All latest pacts**

http://your-pact-broker/pacts/latest

## resources

[Publishing and Retrieving](https://github.com/pact-foundation/pact_broker/wiki/Publishing-and-retrieving-pacts)
