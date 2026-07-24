# TheHive Stack

## Stack Path

```text
/opt/thehive/prod1-thehive
```

## Versions

| Component | Version |
|---|---|
| TheHive | `5.7.1` |
| Cassandra | `4.1.11` |
| Elasticsearch | `8.19.15` |

## Published Port

| Service | Host port | Container port |
|---|---:|---:|
| TheHive UI/API | `9000` | `9000` |

## Design

- TheHive runs in its own Docker Compose project.
- TheHive uses official Elasticsearch for its internal index backend.
- TheHive does not use a local nginx container in this POC.
- TLS, reverse proxy, and public certificates are left to external infrastructure.
- TheHive attaches to `soc-backend` with alias `thehive` for internal Wazuh/OpenSearch webhook calls.

## Example `.env`

Do not commit the real `.env` file.

```dotenv
UID=1000
GID=1000
elasticsearch_password='<ELASTICSEARCH_PASSWORD>'
cassandra_image_version='4.1.11'
elasticsearch_image_version='8.19.15'
thehive_image_version='5.7.1'
cortex_image_version='4.0.1'
nginx_image_version='1.31.1'
```

## Compose Notes

Important Compose settings from the POC:

```yaml
name: thehive

services:
  cassandra:
    image: "cassandra:${cassandra_image_version}"
    hostname: cassandra
    restart: unless-stopped
    user: ${UID}:${GID}
    environment:
      - CASSANDRA_CLUSTER_NAME=TheHive
      - CASSANDRA_AUTHENTICATOR=PasswordAuthenticator
      - CASSANDRA_NUM_TOKENS=4
      - HEAP_NEWSIZE=512M
      - MAX_HEAP_SIZE=1G
    volumes:
      - ./cassandra/data:/var/lib/cassandra
      - ./cassandra/logs:/var/log/cassandra
    networks:
      - thehive-network

  elasticsearch:
    image: "elasticsearch:${elasticsearch_image_version}"
    hostname: elasticsearch
    restart: unless-stopped
    user: ${UID}:0
    environment:
      - http.host=0.0.0.0
      - discovery.type=single-node
      - cluster.name=hive
      - bootstrap.memory_lock=true
      - xpack.security.enabled=true
      - ELASTIC_PASSWORD=${elasticsearch_password}
      - ES_JAVA_OPTS=-Xms1G -Xmx1G
    volumes:
      - ./elasticsearch/data:/usr/share/elasticsearch/data
      - ./elasticsearch/logs:/usr/share/elasticsearch/logs
    networks:
      - thehive-network

  thehive:
    image: "strangebee/thehive:${thehive_image_version}"
    hostname: thehive
    restart: unless-stopped
    command: '--no-config --no-config-secret'
    user: ${UID}:${GID}
    volumes:
      - ./thehive/config:/etc/thehive:ro
      - ./thehive/data/files:/opt/thp/thehive/files
      - ./thehive/logs:/var/log/thehive
    networks:
      thehive-network:
      soc-backend:
        aliases:
          - thehive
    ports:
      - '0.0.0.0:9000:9000'

networks:
  thehive-network:
  soc-backend:
    external: true
```

## TheHive Config

`application.conf` enables TheHive storage and connectors:

```hocon
include "/etc/thehive/secret.conf"

db.janusgraph.storage {
  backend = cql
  hostname = ["cassandra"]
  cql {
    cluster-name = thp
    keyspace = thehive
  }
}

include "/etc/thehive/index.conf"

storage {
  provider: localfs
  localfs {
    location: /opt/thp/thehive/files
  }
}

play.http.context : "/"
scalligraph.modules += org.thp.thehive.connector.cortex.CortexModule
scalligraph.modules += org.thp.thehive.connector.misp.MispModule
```

`index.conf` uses the internal Elasticsearch service:

```hocon
db.janusgraph.index.search {
  backend = elasticsearch
  hostname = ["elasticsearch"]
  index-name = thehive
  elasticsearch.http.auth {
    type = "basic"
    basic {
      username = "elastic"
      password = "<ELASTICSEARCH_PASSWORD>"
    }
  }
}
```

## Cortex Connector

TheHive is configured to load the Cortex module. The Cortex server itself is external to this stack and should be configured in the TheHive UI/API with `<CORTEX_URL>` and `<CORTEX_API_KEY>`.

Automatic analyzer execution is disabled in this POC until Cortex worker failures are resolved.
