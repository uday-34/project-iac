# Postgresql HA Setup on Kubernetes

- For full documentation, refer *https://devopscube.com/deploy-postgresql-statefulset/*

## Postgresql Installation:

- Create Secret for Postgres and Replication Manager.

`$ echo -n 'kcuserpass' | base64`
```
[OUTPUT]
a2N1c2VycGFzcw==
```
- Update Secret in 00-pg-secrets.yaml
```
data:
  admin-password: "a2N1c2VycGFzcw=="
  postgresql-password: "a2N1c2VycGFzcw=="
  repmgr-password: "a2N1c2VycGFzcw=="
```

- Deploy Secret.

`$ kubectl apply -f postgresql/00-pg-secrets.yaml -n <namespace>`

- Deploy Postgresql.

`$ kubectl apply -f postgresql/01-postgres-statefulset.yaml -n <namespace>`

## PGPOOL Installation:

- Pgpool acts as a load balancer for PostgreSQL and forward read/write connections to the primary node while read-only connections are forwarded to standby nodes.

`$ kubectl apply -f pgpool/00-pgpool-deployment.yaml -n <namespace>`

## PGClient Installation (Optional):

`$ kubectl apply -f client/00-psql-client.yaml -n <namespace>`

- To get the password for "postgres" run:

`$ kubectl get secret -n <namespace> pg-secrets -o jsonpath="{.data.postgresql-password}" | base64 --decode`

- To get the password for "repmgr" run:

`$ kubectl get secret -n <namespace> pg-secrets -o jsonpath="{.data.repmgr-password}" | base64 --decode`

- To connect to your database run the following command:

`$ kubectl exec -it pg-client -n <namespace> -- /bin/bash`

I have no name!@pg-client:/`$ PGPASSWORD=kcuserpass psql -h pgpool-svc -p 5432 -U postgres`

- Try some basic sample commands:
```
// Create Database
postgres=# create database db1;
// To connect to new database
postgres=# \c db1;
// Create a table called test
postgres=# create table test (id int primary key not null, value text not null);       
// Insert data in the table.         
postgres=# insert into test values (1, 'kousik');       
postgres=# insert into test values (2, 'sharath');
// Search data
postgres=# select * from test;
```

- Verifying the PostgreSQL Replication
```
postgres=# show pool_nodes;
postgres=# select * from pg_stat_replication;
```