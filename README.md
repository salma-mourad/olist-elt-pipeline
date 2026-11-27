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

## Structure

```
run_pipeline.py          point d'entrée
pipeline/                code Python (config, chargement, transformation, qualité, exports)
sql/transform/           construction du modèle en étoile
sql/quality/             contrôles qualité
sql/analyses/            requêtes d'analyse
main.ipynb               exploration initiale (EDA)
olist_dashboard.twbx     classeur Tableau (avec extrait des données)
olist_dashboard.png      aperçu du dashboard
```

## Stack

Python · PostgreSQL · SQL · psycopg · Tableau Public