<!-- TOC depthFrom:1 depthTo:6 withLinks:1 updateOnSave:1 orderedList:0 -->

- [Schema Dump](#schema-dump)
	- [Tables](#tables)
	- [Views](#views)
	- [Indexes](#indexes)
	- [Query Insertions](#query-insertions)
- [Resources](#resources)
	- [Schema Visualizer](#schema-visualizer)

<!-- /TOC -->
[[_TOC_]]

The DB schema can be visualized by downloading the generated html files from opening [schema-visualizer file](resources/pactbroker/schema-viz.zip).
`index.html` is the entry file to see all the tables and their relationships.
The html files show all the following:

- Schema comments
- Tables and all the columns
- Primary keys
- Foreign keys
- Cross-schema foreign keys
- implied relationships

Read the [Schema Visualizer section](#Schema-Visualizer) to learn more on how the
schema was generated.

![PactBroker Tables Relationship](resources/pactbroker/alltables.png)  |  
|--|--
Fig1. tables relationship in PactBroker Schema.|

# Schema Dump

The following is the DB schema of PactBroker implemented in Rails (sqlite3 syntax.
The whole file can be downloaded here:
- [pactBroker.sqlite](resources/pactbroker/pact_broker_database_sqlite.sql)
- [pactBroker.pg](resources/pactbroker/pact_broker_database_pg.sql)

## Tables

- labels
- pact_publications
- pact_versions
- pacticipants
- schema_info
- tags
- verifications
- versions
- webhook_executions
- webhook_headers
- webhooks

```sql
RAGMA foreign_keys=OFF;

CREATE TABLE `schema_info`
  (
    `version` integer DEFAULT (0) NOT NULL
  );


CREATE TABLE `tags`
  (
    `name` varchar(255) DEFAULT (NULL) NULL,
    `version_id` integer DEFAULT (NULL) NOT NULL,
    `created_at` timestamp DEFAULT (NULL) NOT NULL,
    `updated_at` timestamp DEFAULT (NULL) NOT NULL,
    PRIMARY KEY
      (
        'name', 'version_id'
      ),
    FOREIGN KEY (`version_id`)
      REFERENCES `versions`
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
  );

CREATE TABLE `pacticipants`
  (
    `id` integer DEFAULT (NULL) NOT NULL PRIMARY KEY,
    `name` varchar(255) DEFAULT (NULL) NULL UNIQUE,
    `repository_url` varchar(255) DEFAULT (NULL) NULL,
    `created_at` timestamp DEFAULT (NULL) NOT NULL,
    `updated_at` timestamp DEFAULT (NULL) NOT NULL
  );

CREATE TABLE `versions`
  (
    `id` integer DEFAULT (NULL) NOT NULL PRIMARY KEY,
    `number` varchar(255) DEFAULT (NULL) NULL,
    `repository_ref` varchar(255) DEFAULT (NULL) NULL,
    `pacticipant_id` integer DEFAULT (NULL) NOT NULL,
    `order` integer DEFAULT (NULL) NULL,
    `created_at` timestamp DEFAULT (NULL) NOT NULL,
    `updated_at` timestamp DEFAULT (NULL) NOT NULL,
    FOREIGN KEY (`pacticipant_id`)
      REFERENCES `pacticipants`
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
  );

CREATE TABLE `webhooks`
  (
    `id` integer NOT NULL
      PRIMARY KEY AUTOINCREMENT,
    `uuid` varchar(255) NOT NULL
      CONSTRAINT `uq_webhook_uuid` UNIQUE,
    `method` varchar(255) NOT NULL,
    `url` varchar(255) NOT NULL,
    `body` varchar(255),
    `is_json_request_body` Boolean,
    `consumer_id` integer NOT NULL
      CONSTRAINT `fk_webhooks_consumer`
      REFERENCES `pacticipants`,
    `provider_id` integer NOT NULL
      CONSTRAINT `fk_webhooks_provider`
      REFERENCES `pacticipants`,
    `created_at` timestamp,
    `updated_at` timestamp,
    `username` varchar(255),
    `password` varchar(255)
  );

CREATE TABLE `webhook_headers`
  (
    `name` varchar(255) NOT NULL,
    `value` varchar(255),
    `webhook_id` integer NOT NULL
      CONSTRAINT `fk_webhookheaders_webhooks`
      REFERENCES `webhooks`,
    CONSTRAINT `webhooks_headers_pk`
    PRIMARY KEY (`webhook_id`, `name`)
  );

CREATE TABLE `pact_versions`
  (
    `id` integer DEFAULT (NULL) NOT NULL
      PRIMARY KEY AUTOINCREMENT,
    `consumer_id` integer DEFAULT (NULL) NOT NULL,
    `provider_id` integer DEFAULT (NULL) NOT NULL,
    `sha` varchar(255) DEFAULT (NULL) NOT NULL,
    `content` mediumtext DEFAULT (NULL) NULL,
    `created_at` timestamp DEFAULT (NULL) NOT NULL,
    FOREIGN KEY (`consumer_id`)
      REFERENCES `pacticipants`
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    FOREIGN KEY (`provider_id`)
      REFERENCES `pacticipants`
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
  );

CREATE TABLE `pact_publications`
  (
    `id` integer NOT NULL
      PRIMARY KEY AUTOINCREMENT,
    `consumer_version_id` integer NOT NULL
      REFERENCES `versions`,
    `provider_id` integer NOT NULL
      REFERENCES `pacticipants`,
    `revision_number` integer NOT NULL,
    `pact_version_id` integer NOT NULL
      REFERENCES `pact_versions`,
    `created_at` timestamp NOT NULL
  );


CREATE TABLE `verifications`
  (
    `id` integer NOT NULL
      PRIMARY KEY AUTOINCREMENT,
    `number` integer,
    `success` Boolean NOT NULL,
    `provider_version` varchar(255) NOT NULL,
    `build_url` varchar(255),
    `pact_version_id` integer NOT NULL
      REFERENCES `pact_versions`,
    `execution_date` timestamp NOT NULL,
    `created_at` timestamp NOT NULL
  );

CREATE TABLE `webhook_executions`
  (
    `id` integer NOT NULL
      PRIMARY KEY AUTOINCREMENT,
    `webhook_id` integer
      REFERENCES `webhooks`,
    `pact_publication_id` integer
      REFERENCES `pact_publications`,
    `consumer_id` integer NOT NULL
      REFERENCES `pacticipants`,
    `provider_id` integer NOT NULL
      REFERENCES `pacticipants`,
    `success` Boolean NOT NULL,
    `logs` mediumtext,
    `created_at` timestamp NOT NULL
  );

CREATE TABLE `labels`
  (
    `name` varchar(255) NOT NULL,
    `pacticipant_id` integer NOT NULL
      REFERENCES `pacticipants`,
    `created_at` timestamp NOT NULL,
    `updated_at` timestamp NOT NULL,
    CONSTRAINT `labels_pk`
    PRIMARY KEY (`pacticipant_id`, `name`)
  );

```

## Views

```sql
CREATE VIEW `all_pact_publications` AS
SELECT
  `pact_publications`.`id`,
  `c`.`id` AS 'consumer_id',
  `c`.`name` AS 'consumer_name',
  `cv`.`id` AS 'consumer_version_id',
  `cv`.`number` AS 'consumer_version_number',
  `cv`.`order` AS 'consumer_version_order',
  `p`.`id` AS 'provider_id',
  `p`.`name` AS 'provider_name',
  `pact_publications`.`revision_number`,
  `pv`.`id` AS 'pact_version_id',
  `pv`.`sha` AS 'pact_version_sha',
  `pact_publications`.`created_at`
FROM
  `pact_publications`
  INNER JOIN
    `versions` AS 'cv'
    ON (`cv`.`id` = `pact_publications`.`consumer_version_id`)
  INNER JOIN
    `pacticipants` AS 'c'
    ON (`c`.`id` = `cv`.`pacticipant_id`)
  INNER JOIN
    `pacticipants` AS 'p'
    ON (`p`.`id` = `pact_publications`.`provider_id`)
  INNER JOIN
    `pact_versions` AS 'pv'
    ON (`pv`.`id` = `pact_publications`.`pact_version_id`);

CREATE VIEW `latest_pact_publication_revision_numbers` AS
SELECT
  provider_id,
  consumer_id,
  consumer_version_order,
  MAX(revision_number) AS latest_revision_number
FROM
  all_pact_publications
GROUP BY
  provider_id,
  consumer_id,
  consumer_version_order;

CREATE VIEW `latest_pact_publications_by_consumer_versions` AS
SELECT
  app.*
FROM
  all_pact_publications app
  INNER JOIN
    latest_pact_publication_revision_numbers lr
    ON app.consumer_id = lr.consumer_id
    AND app.provider_id = lr.provider_id
    AND app.consumer_version_order = lr.consumer_version_order
    AND app.revision_number = lr.latest_revision_number;

CREATE VIEW `latest_pact_consumer_version_orders` AS
SELECT
  provider_id,
  consumer_id,
  MAX(consumer_version_order) AS latest_consumer_version_order
FROM
  all_pact_publications
GROUP BY
  provider_id,
  consumer_id;

CREATE VIEW `latest_pact_publications` AS
SELECT
  lpcv.*
FROM
  latest_pact_publications_by_consumer_versions lpcv
  INNER JOIN
    latest_pact_consumer_version_orders lp
    ON lpcv.consumer_id = lp.consumer_id
    AND lpcv.provider_id = lp.provider_id
    AND lpcv.consumer_version_order = latest_consumer_version_order;

CREATE VIEW `latest_tagged_pact_consumer_version_orders` AS
SELECT
  provider_id,
  consumer_id,
  t.name AS tag_name,
  MAX(consumer_version_order) AS latest_consumer_version_order
FROM
  latest_pact_publications_by_consumer_versions ap
  INNER JOIN
    tags t
    ON t.version_id = ap.consumer_version_id
GROUP BY
  provider_id,
  consumer_id,
  t.name;

CREATE VIEW `latest_tagged_pact_publications` AS
SELECT
  lp.*,
  o.tag_name
FROM
  latest_pact_publications_by_consumer_versions lp
  INNER JOIN
    latest_tagged_pact_consumer_version_orders o
    ON lp.consumer_id = o.consumer_id
    AND lp.provider_id = o.provider_id
    AND lp.consumer_version_order = latest_consumer_version_order;

CREATE VIEW `latest_verifications` AS
SELECT
  v.id,
  v.number,
  v.success,
  v.provider_version,
  v.build_url,
  v.pact_version_id,
  v.execution_date,
  v.created_at
FROM
  verifications v
  INNER JOIN
    (
      SELECT
        pact_version_id,
        MAX(number) latest_number
      FROM
        verifications
      GROUP BY
        pact_version_id
    )
    lv
    ON v.pact_version_id = lv.pact_version_id
    AND v.number = lv.latest_number;
```

## Indexes

```sql

CREATE UNIQUE INDEX `verifications_pact_version_id_number_index` ON `verifications` (`pact_version_id`, `number`);

CREATE INDEX `ndx_ver_num` ON `versions` (`number`);

CREATE INDEX `ndx_ver_ord` ON `versions` (`order`);

CREATE UNIQUE INDEX `uq_ver_ppt_ord` ON `versions` (`pacticipant_id`, `order`);

CREATE INDEX `ndx_ppt_name` ON `pacticipants` (`name`);

CREATE INDEX `ndx_tag_name` ON `tags` (`name`);


```

## Query Insertions

The following are the insertions examples:

```sql


INSERT INTO
  "schema_info"
VALUES
  (
    37
  )
;

INSERT INTO
  "pacticipants"
VALUES
  (
    1, 'Animal Service', NULL, '2014-11-18 06:28:36.261868', '2014-11-18 06:28:36.261868'
  )
;

INSERT INTO
  "pacticipants"
VALUES
  (
    2, 'Zoo App', NULL, '2014-11-18 06:28:36.290466', '2014-11-18 06:28:36.290466'
  )
;

INSERT INTO
  "pacticipants"
VALUES
  (
    3, 'Bar', NULL, '2017-05-23 06:10:23.235822', '2017-05-23 06:10:23.235822'
  )
;

INSERT INTO
  "pacticipants"
VALUES
  (
    4, 'Foo', NULL, '2017-05-23 06:10:23.239004', '2017-05-23 06:10:23.239004'
  )
;

INSERT INTO
  "versions"
VALUES
  (
    1, '1.0.0', NULL, 2, 0, '2014-11-18 06:28:36.295750', '2014-11-18 06:28:36.333021'
  )
;

INSERT INTO
  "versions"
VALUES
  (
    2, '1.0.1', NULL, 2, 1, '2015-01-19 22:13:57.743993',
    '2015-01-19 22:13:57.746417'
  )
;

INSERT INTO
  "versions"
VALUES
  (
    3, '1.0.2', NULL, 2, 2, '2016-11-08 22:45:37.244731',
    '2016-11-08 22:45:37.274760'
  )
;

INSERT INTO
  "versions"
VALUES
  (
    4, '1.0.0', NULL, 4, 0, '2017-05-23 06:10:23.243015',
    '2017-05-23 06:10:23.245281'
  )
;




INSERT INTO "pact_versions"
VALUES
  (
    1,2,1,'15a22e805caa9d0153b815fc6566a0c03d4a82ae',
    '{
        "provider": {
          "name": "Animal Service"
        },
        "consumer": {
          "name": "Zoo App"
        },
        "interactions": [
          {
            "description": "a request for an alligator",
            "provider_state": "there is an alligator named Mary",
            "request": {
              "method": "get",
              "path": "/alligators/Mary",
              "headers": {
                "Accept": "application/json"
              }
            },
            "response": {
              "status": 200,
              "headers": {
                "Content-Type": "application/json;charset=utf-8"
              },
              "body": {
                "name": "Mary"
              }
            }
          },
          {
            "description": "a request for an alligator",
            "provider_state": "there is not an alligator named Mary",
            "request": {
              "method": "get",
              "path": "/alligators/Mary",
              "headers": {
                "Accept": "application/json"
              }
            },
            "response": {
              "status": 404
            }
          },
          {
            "description": "a request for an alligator",
            "provider_state": "an error occurs retrieving an alligator",
            "request": {
              "method": "get",
              "path": "/alligators/Mary",
              "headers": {
                "Accept": "application/json"
              }
            },
            "response": {
              "status": 500,
              "headers": {
                "Content-Type": "application/json;charset=utf-8"
              },
              "body": {
                "error": "Argh!!!"
              }
            }
          }
        ],
        "metadata": {
          "pactSpecificationVersion": "1.0.0"
        }
      }',
      '2014-11-18 06:28:36.340041'
    );


INSERT INTO "pact_versions"
VALUES
  (
    3,2,1,'23b64b5c5f5baf0e56dd92c4deddf9eb1e249d11',
    '{
      "provider": {
        "name": "Animal Service"
      },
      "consumer": {
        "name": "Zoo App"
      },
      "interactions": [
        {
          "description": "a request for an alligator",
          "provider_state": "there is an alligator named Mary",
          "request": {
            "method": "get",
            "path": "/alligators/Mary",
            "headers": {
              "Accept": "application/json"
            }
          },
          "response": {
            "status": 200,
            "headers": {
              "Content-Type": "application/json;charset=utf-8"
            },
            "body": {
              "name": "Mary"
            }
          }
        },
        {
          "description": "a request for an alligator",
          "provider_state": "there is not an alligator named Mary",
          "request": {
            "method": "get",
            "path": "/alligators/Mary",
            "headers": {
              "Accept": "application/json"
            }
          },
          "response": {
            "status": 404
          }
        },
        {
          "description": "a request for an alligator",
          "provider_state": "an error occurs retrieving an alligator",
          "request": {
            "method": "get",
            "path": "/alligators/Mary",
            "headers": {
              "Accept": "application/json"
            }
          },
          "response": {
            "status": 500,
            "headers": {
              "Content-Type": "application/json;charset=utf-8"
            },
            "body": {
              "error": "Argh!!!"
            }
          }
        },
        {
          "description": "a request for an alligator''s sister",
          "provider_state": "there is an alligator named Mary",
          "request": {
            "method": "get",
            "path": "/alligators/Mary/sister",
            "headers": {
              "Accept": "application/json"
            }
          },
          "response": {
            "status": 200,
            "headers": {
              "Content-Type": "application/json;charset=utf-8"
            },
            "body": {
              "name": "Sue"
            }
          }
        }
      ],
      "metadata": {
        "pactSpecificationVersion": "1.0.0"
      }
    }',
    '2015-01-19 22:15:10.964768'
  );

INSERT INTO "pact_versions"
VALUES
  (
    4,4,3,'73cd294d54d900e5ebb313896b1df8d1da8914f9',
    '{
      "consumer": {
        "name": "Foo"
      },
      "provider": {
        "name": "Bar"
      },
      "interactions": [
        {
          "description": "a retrieve thing request",
          "request": {
            "method": "get",
            "path": "/thing"
          },
          "response": {
            "status": 200,
            "headers": {
              "Content-Type": "application/json"
            },
            "body": [
              {
                "status": "4"
              }
            ],
            "matchingRules": {
              "$.body": {
                "min": 1
              },
              "$.body[*].*": {
                "match": "type"
              },
              "$.body[*].status": {
                "match": "regex",
                "regex": "\\d+"
              }
            }
          }
        }
      ],
      "metadata": {
        "pactSpecification": {
          "version": "2.0.0"
        }
      }
    }',
    '2017-05-23 06:10:23.249813'
  );


INSERT INTO
    "pact_publications"
  VALUES
    (
      1, 1, 1, 1, 1, '2014-11-18 06:28:36.340041'
    )
  ;

INSERT INTO
    "pact_publications"
  VALUES
    (
      2, 2, 1, 1, 3, '2015-01-19 22:15:10.969518'
    )
  ;

INSERT INTO
    "pact_publications"
  VALUES
    (
      3, 3, 1, 1, 1, '2016-11-08 22:45:37.291839'
    )
  ;

INSERT INTO
    "pact_publications"
  VALUES
    (
      4, 4, 3, 1, 4, '2017-05-23 06:10:23.252829'
    )
  ;
  DELETE
  FROM
    sqlite_sequence;


INSERT INTO
    "sqlite_sequence"
  VALUES
    (
      'pact_versions', 4
    )
  ;

INSERT INTO
    "sqlite_sequence"
  VALUES
    (
      'pact_publications', 4
    )
  ;

```

# Resources

## Schema Visualizer

Using [schemaspy](http://schemaspy.org/)
1. download the schemaspy jar file from github: https://github.com/schemaspy/schemaspy or sourceforge  https://sourceforge.net/projects/schemaspy/files/
2. download JDBC driver for your Database. For example sqlite driver here: https://bitbucket.org/xerial/sqlite-jdbc/downloads/
3. Install Graphiz http://www.graphviz.org/Download..php
4. create a properties file like this  ([sqlite.properties](resources/pactbroker/sqlite.properties)):
5. run the following command `java -jar schemaSpy_5.0.0.jar -t sqlite -o schema-viz/ -db pact_broker_database.sqlite3 -sso -connprops sqlite.properties -renderer :quartz`
