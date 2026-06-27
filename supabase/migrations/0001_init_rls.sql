-- OrientCI — schéma initial et Row Level Security
-- Principe : la sécurité réelle est appliquée ici, pas dans l'application.
-- Même un client Flutter compromis ne peut pas dépasser ces règles.

create extension if not exists pgcrypto;

create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in
    ('enseignant','directeur_ecole','iepp_drena','auditeur_habg','administrateur')),
  circonscription text,
  etablissement_id uuid
);

create table dossiers (
  id uuid primary key default gen_random_uuid(),
  enseignant_id uuid not null references profiles(id),
  statut text not null check (statut in ('en_attente','validee','effective','refusee')),
  reference text not null unique,
  specialite text,
  zone_souhaitee text,
  anciennete_annees integer default 0,
  created_at timestamptz default now()
);

create table postes_vacants (
  id uuid primary key default gen_random_uuid(),
  matiere text not null,
  region text not null,
  niveau text,
  urgence text check (urgence in ('critique','urgent','moyen','faible')),
  declare_par uuid references profiles(id),
  statut_validation text default 'en_attente',
  created_at timestamptz default now()
);

-- Table physiquement et logiquement isolée des identités : aucune colonne
-- ne référence un utilisateur, aucune jointure n'est possible.
create table signalements (
  id uuid primary key default gen_random_uuid(),
  tracking_code text not null unique,
  contenu_chiffre text not null,
  categorie text not null,
  statut text default 'recu',
  created_at timestamptz default now()
);

create table audit_log (
  seq bigint generated always as identity primary key,
  event text not null,
  actor_role text not null,
  target_reference text,
  prev_hash text not null,
  row_hash text not null,
  created_at timestamptz default now()
);

alter table profiles enable row level security;
alter table dossiers enable row level security;
alter table postes_vacants enable row level security;
alter table signalements enable row level security;
alter table audit_log enable row level security;

-- Un enseignant ne voit que son propre dossier.
create policy dossier_self_select on dossiers
  for select using (enseignant_id = auth.uid());

-- IEPP/DRENA voient les dossiers de leur circonscription uniquement.
create policy dossier_regional_select on dossiers
  for select using (
    exists (
      select 1 from profiles p
      where p.id = auth.uid()
        and p.role = 'iepp_drena'
        and p.circonscription = (
          select circonscription from profiles where id = dossiers.enseignant_id
        )
    )
  );

-- Seul un directeur d'école peut déclarer un poste vacant.
create policy poste_insert_directeur on postes_vacants
  for insert with check (
    exists (select 1 from profiles where id = auth.uid() and role = 'directeur_ecole')
  );

-- Signalements : insertion ouverte (anonyme), aucune lecture autorisée
-- depuis l'application — seule une fonction serveur dédiée, exécutée
-- avec une clé de service distincte de celle de l'app, peut les lire
-- pour transmission chiffrée à la HABG.
create policy signalement_insert_anyone on signalements
  for insert with check (true);

create policy signalement_no_select on signalements
  for select using (false);

-- Journal d'audit : écriture par fonctions serveur uniquement, lecture
-- réservée aux auditeurs HABG et administrateurs.
create policy audit_select_auditeur on audit_log
  for select using (
    exists (
      select 1 from profiles
      where id = auth.uid() and role in ('auditeur_habg','administrateur')
    )
  );

revoke insert, update, delete on audit_log from authenticated, anon;
