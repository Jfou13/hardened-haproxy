# Hardening Haproxy - WAF haproxy

Ce guide détaille la procédure de mise en place d'une configuration renforcée d'haproxy

## Prérequis

- **Version minimale haproxy** : haproxy 2.8

Cette configuration renforcée d'haproxy s'appuie sur plusieurs analyses de données stockées dans des tables nommées stick-tables.\
Nous avons prévu 1 stick-table, 1 stick-counter par règles.

Le maximum autorisé est de 3 pour les version < 2.8\
Il faut donc passer sur une version haproxy >= 2.8 pour pouvoir augmenter le nombre max de table.

**Installation d'haproxy**

Ce lien peut être utiliser pour avoir les commandes nécéssaires : https://haproxy.debian.net/
Exemple pour une version LTS 3.2 sur du Debian 12

```bash
curl https://haproxy.debian.net/haproxy-archive-keyring.gpg \
      > /usr/share/keyrings/haproxy-archive-keyring.gpg
echo deb "[signed-by=/usr/share/keyrings/haproxy-archive-keyring.gpg]" \
      http://haproxy.debian.net bookworm-backports-3.2 main \
      > /etc/apt/sources.list.d/haproxy.list
apt-get update
apt-get install haproxy=3.2.\*
```

**Configuration du nombre de stick-counters**

```conf
global
    tune.stick-counters 9
```

---
## Phase d'analyse

Cette procédure repose sur une phase d'étude préalable que nous avons fait en s'appuyant sur de l'analyse de logs.\
Celle-ci nous a permis d'identifier plusieurs axes de renforcement de la configuration :

**Bande passante**
- Limite de bande passante par IP

**Interdictions**
- Interdiction de certains paramètres dans l'url (exemple: ../etc/passwd)
- Interdiction sur des paramètres d'injection SQL dans l'url (exemple: union) 
- Interdiction sur des extensions (exemple: .sql)
- Interdiction de certains Path (exemple: /xmlrpc.php)
- Interdiction de user-agent vide
- Interdiction de user-agent connus comme étant mauvais
- Interdiction d'IP en provenance du Cloud Service Provider digitalocean
- Interdiction de faire certain type de méthode comme DELETE

**Ralentissements**
- Ralentisement de user-agent connus comme étant crawler d'IA comme GPTBot
- Ralentisement si dépassement de la limite du nombre de POST pendant une période données
- Ralentisement si dépassement de la limite du nombre de POST sur certains PATH comme /wp-login.php pendant une période données
- Ralentisement si dépassement de la limite du nombre de connections simultanées par IP / HOST pendant une période données
- Ralentisement si dépassement de la limite du nombre de requetes par IP / HOST pendant une période données
- Ralentisement si dépassement de la limite du nombre de requette terminant par .php pendant une période données

Exemple d'analyse sur le nombre de requette de fichier .php par IP sur 20 minutes:
```bash
# grep -E '11:[12][0-9]:' /var/log/haproxy/haproxy.log | grep "\.php" | awk '{ print $6 }' | sort -n | uniq -c | sort -nr | head -20
    457 1.2.3.4
    454 2.3.4.5
    285 3.4.5.6
```

---
## Schéma explicatif

### Macro

![](img/hardening_haproxy_macro.excalidraw.png)

---
### Détaillé

![](img/hardening_haproxy_2.excalidraw.png)

# Authors: jfou & tchv
# License: MIT