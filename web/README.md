# External DB user provider
This repo contains a kubernetes resource to create DB users in external (or also internal, probably) databases
to automate DB user bootstrapping. It is currently compatible with postgres and mariadb/mysql.  
The provider itself is very minimalistic and might not fit your use case, so customisation might be necesarry.

## Setting it up
You will need to add the helm repository first via ``helm repo add db-user-provider https://notepass.github.io/external-db-user-provider/charts``.
Then install the chart via: ``helm install db-user-provider db-user-provider/db-user-provider --namespace db-user-provider``.

The default configuration expects two secrets in the namespace the chart is deployed to:
- pg-admin-creds
- mariadb-admin-creds

Both should contain the fields ``username`` and ``password``. These store the users which will create the DB users.
Because of this, both those users will need superuser privileges.
This is also, why it is advisable to deploy this application to its own namespace.

The name of the secrets as well as the keys for username and password can be changed via the values file.
Just have a look at the default file as a reference, it is quite small.

**Note:** As OCI helm charts break my workflow completely, this chart is not deployed via OCI and can only be accessed
as a proper helm repo chart!

## Using it
The provider comes with the CRD ``DbUserRequest``. You will need to create a ``DbUserRequest``
object for each DB User you would like. This is then getting picked up by the controller, which will create
the according user and then create a secret with the generated username and password for the requested DB name.
Afterwards the Status of the DbUserRequest object is updated accordingly.

If the secret which should be generated already exists, no user will be created and only the Status of the object will be updated.

This behaviour should make it safe to redeploy DbUserRequest objects for secrets that already exist. So this
controller should work with CI/CD tools like ArgoCD (which I am using).

A DbUserRequest looks like this:
```yaml
apiVersion: notepass.de/v1
kind: DbUserRequest
metadata:
  name: db-user-test1
spec:
  db_type: postgres # or mariadb
  db_name: my_db_name # name of the DB to be created. Will also be used as the username
  secret_name: db-user-test1-secret # Secret to store the DB credentials into
  custom_db_name_prop: pgsql # Optional parameter: Will add a dbTypeCustom to the secret, see the information on the created secret for this to make more sense
  custom_username_prop: dbUsername # Optional parameter: Will add a second username field named dbUsername to the secret. The dbUser field is always generated as well
  custom_password_prop: dbPassword # Optional parameter: Will add a second password field named dbPassword to the secret. The dbPass field is always generated as well
```

This will create the following secret (Keys can currently not be renamed). The secret is created in the same namespace as the DbUserRequest.
```yaml
dbDb: my_db_name
dbHost: 127.0.0.1 # Will use the host value of the according DB type from the values file
dbPass: <24 alphanumerical character random password>
dbSchema: public # Only generated for posgres, always public
dbType: postgres # or mariadb
dbTypeAlt: postgresql # or mysql
dbTypeCustom: pgsql # Value from custom_db_name_prop in request. Field does not exist if not set in request
dbUser: my_db_name
dbUsername: my_db_name # Field name taken from custom_username_prop in request, contains the username. Field does not exist if not set in request
dbPassword: <24 alphanumerical character random password> # Field name taken from custom_password_prop in request, contains the password. Field does not exist if not set in request
```

The ``dbUser`` and ``dbPass`` fields are always generated, even when ``custom_username_prop``/``custom_password_prop`` are set.
The values of ``custom_username_prop`` and ``custom_password_prop`` are used as secret field names, so they must be valid
Kubernetes secret keys (letters, digits, ``-``, ``_`` and ``.``) and must not collide with one of the generated fields above.
The value of ``custom_db_name_prop`` must not duplicate an existing type field: ``postgres``, ``postgresql``, ``mysql`` and ``mariadb`` are rejected.