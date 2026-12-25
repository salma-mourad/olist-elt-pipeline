# Olist — Pipeline ELT & analyse e-commerce

Pipeline de données de bout en bout sur le dataset public **Olist** (≈ 100 000 commandes passées sur une marketplace brésilienne entre 2016 et 2018) :
ingestion des CSV bruts dans **PostgreSQL**, modélisation en **étoile**, **contrôles qualité** automatisés, analyses SQL, puis visualisation dans **Tableau**.

## Dashboard

👉 **[Voir le dashboard interactif sur Tableau Public](https://public.tableau.com/app/profile/salma.mourad/viz/olist_dashboard_17957702368830/olist_dashboard)**

![Dashboard Olist](olist_dashboard.png)

## Architecture

```
CSV bruts (Data/)
   │  1. Extract & Load  — Python + COPY PostgreSQL
   ▼
schéma raw          8 tables, colonnes TEXT, copie fidèle des sources
   │  2. Transform       — SQL (sql/transform/)
   ▼
schéma analytics    modèle en étoile
   │                  fact_order_items  (grain : 1 article commandé)
   │                  dim_customers · dim_products · dim_sellers · dim_date
   │                  v_order_items     (vue à plat pour Tableau)
   │  3. Contrôles qualité — SQL (sql/quality/)
   │  4. Analyses          — SQL (sql/analyses/) → outputs/*.csv
   │                       + export outputs/tableau_order_items.csv
   ▼
Dashboard Tableau
```

## Choix de transformation

| Problème dans les données brutes | Traitement |
|---|---|
| 551 commandes ont plusieurs avis (doublons à la jointure) | un seul avis par commande, le plus récent (`ROW_NUMBER`) |
| 646 commandes livrées sans avis | conservées (`LEFT JOIN`), note à `NULL` |
| Plusieurs paiements par commande | agrégés : moyen principal, nombre max de mensualités |
| Catégories en portugais | traduites via la table de correspondance |
| Dates stockées en texte | converties en `TIMESTAMP` ; délais calculés en jours |

## Contrôles qualité

Exécutés à chaque lancement. Un contrôle `error_*` en échec **arrête le pipeline** ; un `warn_*` est seulement signalé.

- table de faits non vide
- autant de lignes que d'articles bruts (aucune perte ni duplication après jointures)
- clés étrangères renseignées, montants positifs, notes entre 1 et 5
- une seule note par commande
- avertissements : commandes livrées sans date de livraison, sans avis, livrées avant l'achat

## Principaux résultats (commandes livrées)

- **96 478 commandes**, **13,2 M R$** de chiffre d'affaires, panier moyen **137 R$**
- **8,1 %** des commandes sont livrées en retard
- Note moyenne **4,21 / 5** pour les commandes à l'heure contre **2,55 / 5** pour celles en retard : le délai de livraison est le premier levier de satisfaction
- Les notes de 1 correspondent à un délai moyen de 19,6 jours, contre 10,7 jours pour les notes de 5
- Pic des ventes en novembre 2017 (Black Friday)
- Les États du Nord-Est (MA, AL, CE…) concentrent les taux de retard les plus élevés

## Lancer le projet

Prérequis : Python 3.11+, PostgreSQL en local.

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python run_pipeline.py
```

Les CSV sont à placer dans `Data/` ([dataset Olist sur Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)).
La connexion par défaut est `postgresql://<user>@localhost:5432/postgres` ; elle se modifie avec la variable d'environnement `OLIST_DB_URL`.

## Version Databricks

Le dossier [`databricks/`](databricks/) contient un notebook qui reprend tout le pipeline (chargement, modèle en étoile, contrôles qualité, analyses), adapté à **Databricks Free Edition**. Le pipeline PostgreSQL reste la version de référence et n'est pas modifié.

### Pourquoi Databricks ?

- **Tout au même endroit** : fichiers, tables, SQL, Python et résultats dans un seul notebook, sans base de données à installer.
- **Passage à l'échelle** : Spark répartit les calculs sur plusieurs machines. Olist (≈ 100 000 commandes) tient largement dans PostgreSQL ; l'intérêt est ici de montrer que le même modèle se transpose sur une plateforme conçue pour de plus gros volumes.
- **Tables Delta** : écritures transactionnelles et historique des versions.

### Ce qui change par rapport à PostgreSQL

| PostgreSQL | Databricks |
|---|---|
| `COPY` vers le schéma `raw` | lecture des CSV depuis un volume Unity Catalog vers `olist_raw` |
| `generate_series` | `explode(sequence(...))` |
| `(ARRAY_AGG(... ORDER BY ...))[1]` | `max_by(...)` |
| `EXTRACT(EPOCH FROM ...)` | `timestampdiff(SECOND, ...)` |
| `x::TYPE` | `CAST(x AS TYPE)` |
| `INITCAP` | expression régulière (les règles de découpage des mots diffèrent) |
| index | supprimés (pas d'index sur les tables Delta) |
| clés primaires et étrangères | deux contrôles qualité supplémentaires (Databricks n'applique pas ces contraintes) |

### Exécuter le notebook

1. Dans Databricks, **Workspace** → menu ⋮ → **Import** → `databricks/olist_databricks.ipynb`.
2. Exécuter la première cellule de code : elle crée les schémas `olist_raw` et `olist_analytics`, et le volume `olist_raw.csv`.
3. **New** → **Add or upload data** → **Upload files to a volume** : déposer les 8 CSV dans `/Volumes/workspace/olist_raw/csv`.
4. Cliquer sur **Run all**. La section 4 compare les résultats aux chiffres de référence ci-dessus.

### État des tests

Le notebook a été vérifié en local avec Apache Spark 4.0 (Spark Connect), en comparant ses tables et ses analyses à celles du pipeline PostgreSQL : aucun écart.

Il a ensuite été exécuté sur Databricks Free Edition avec le dataset complet (décembre 2026) : les cinq chiffres de référence (commandes livrées, chiffre d'affaires, taux de retard, notes moyennes à l'heure et en retard) sont identiques à ceux de PostgreSQL.

## Structure

```
run_pipeline.py          point d'entrée
pipeline/                code Python (config, chargement, transformation, qualité, exports)
sql/transform/           construction du modèle en étoile
sql/quality/             contrôles qualité
sql/analyses/            requêtes d'analyse
databricks/              notebook Databricks (version Spark du pipeline)
main.ipynb               exploration initiale (EDA)
olist_dashboard.twbx     classeur Tableau (avec extrait des données)
olist_dashboard.png      aperçu du dashboard
```

## Stack

Python · PostgreSQL · SQL · psycopg · Tableau Public