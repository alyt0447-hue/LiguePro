-- ════════════════════════════════════════════════════════════════════
-- LiguePro — Schéma Supabase (PostgreSQL)
-- À exécuter dans : Supabase Dashboard → SQL Editor
-- ════════════════════════════════════════════════════════════════════

-- Types
create type user_role as enum ('joueur', 'recruteur', 'club', 'supporter', 'super_admin');
create type post_type as enum ('photo', 'video');
create type subscription_status as enum ('none', 'active', 'expired', 'cancelled');

-- ── Profils utilisateurs ──────────────────────────────────────────────
create table profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text unique not null,
  display_name text not null,
  role user_role not null default 'supporter',
  avatar_url text,
  bio text,
  is_verified boolean not null default false,
  subscription_plan text,
  subscription_status subscription_status not null default 'none',
  subscription_expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Met à jour updated_at automatiquement
create or replace function touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;

create trigger profiles_touch before update on profiles
  for each row execute function touch_updated_at();

-- Crée automatiquement un profil à l'inscription
create or replace function handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into profiles (id, username, display_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'username', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data ->> 'display_name', new.raw_user_meta_data ->> 'username', split_part(new.email, '@', 1)),
    coalesce((new.raw_user_meta_data ->> 'role')::user_role, 'supporter')
  );
  return new;
end; $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();

-- ── Fiches joueurs (CV sportif) ───────────────────────────────────────
create table player_profiles (
  user_id uuid primary key references profiles (id) on delete cascade,
  position text not null,
  secondary_position text,
  strong_foot text not null default 'Droit',
  height_cm int not null,
  weight_kg int not null,
  age int not null,
  current_club text not null,
  region text not null,
  bio text,
  post_count int not null default 0,
  follower_count int not null default 0,
  profile_views int not null default 0,
  created_at timestamptz not null default now()
);

-- ── Publications (feed) ───────────────────────────────────────────────
create table posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references profiles (id) on delete cascade,
  type post_type not null,
  caption text not null default '',
  media_url text not null,
  video_duration_sec int,
  like_count int not null default 0,
  comment_count int not null default 0,
  created_at timestamptz not null default now()
);
create index posts_created_idx on posts (created_at desc);
create index posts_author_idx on posts (author_id);

-- ── Stories (24h) ─────────────────────────────────────────────────────
create table stories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles (id) on delete cascade,
  media_url text not null,
  created_at timestamptz not null default now()
);
create index stories_created_idx on stories (created_at desc);

-- ── Messagerie (DM) ───────────────────────────────────────────────────
create table conversations (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now()
);

create table conversation_participants (
  conversation_id uuid not null references conversations (id) on delete cascade,
  user_id uuid not null references profiles (id) on delete cascade,
  primary key (conversation_id, user_id)
);

create table messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references conversations (id) on delete cascade,
  sender_id uuid not null references profiles (id) on delete cascade,
  content text not null,
  media_url text,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index messages_conv_idx on messages (conversation_id, created_at);

-- ── Sondages officiels ────────────────────────────────────────────────
create table polls (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  question text not null,
  ends_at timestamptz not null,
  total_votes int not null default 0,
  created_at timestamptz not null default now()
);

create table poll_options (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references polls (id) on delete cascade,
  label text not null,
  votes int not null default 0
);

create table poll_votes (
  poll_id uuid not null references polls (id) on delete cascade,
  option_id uuid not null references poll_options (id) on delete cascade,
  user_id uuid not null references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (poll_id, user_id)  -- 1 vote par sondage et par utilisateur
);

-- ── Actualités Ligue 1 (CMS Super-Admin) ───────────────────────────────
create table news (
  id uuid primary key default gen_random_uuid(),
  tag text not null default 'Actualité Ligue 1',
  text text not null,
  created_at timestamptz not null default now()
);

-- ── Abonnements (FedaPay) ─────────────────────────────────────────────
create table subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles (id) on delete cascade,
  plan_id text not null,
  plan_name text not null,
  amount_fcfa int not null,
  method text not null,               -- 'orange_money' | 'moov_money' | 'card'
  fedapay_transaction_id text unique,
  status text not null default 'pending',  -- pending | active | failed | expired
  created_at timestamptz not null default now(),
  activated_at timestamptz,
  expires_at timestamptz
);
create index subscriptions_user_idx on subscriptions (user_id);

-- ════════════════════════════════════════════════════════════════════
-- Row Level Security (RLS)
-- ════════════════════════════════════════════════════════════════════
alter table profiles enable row level security;
alter table player_profiles enable row level security;
alter table posts enable row level security;
alter table stories enable row level security;
alter table conversations enable row level security;
alter table conversation_participants enable row level security;
alter table messages enable row level security;
alter table polls enable row level security;
alter table poll_options enable row level security;
alter table poll_votes enable row level security;
alter table news enable row level security;
alter table subscriptions enable row level security;

-- Helper : rôle de l'utilisateur courant
create or replace function my_role() returns user_role
language sql stable security definer as $$
  select role from profiles where id = auth.uid();
$$;

-- Profiles : lecture publique (authentifié), modification soi-même
create policy "profiles_read" on profiles for select to authenticated using (true);
create policy "profiles_update_own" on profiles for update to authenticated
  using (id = auth.uid());

-- Player profiles : lecture publique, écriture soi-même
create policy "players_read" on player_profiles for select to authenticated using (true);
create policy "players_write_own" on player_profiles for insert to authenticated
  with check (user_id = auth.uid());
create policy "players_update_own" on player_profiles for update to authenticated
  using (user_id = auth.uid());

-- Posts : lecture pour tous les connectés ; publication = abonnés actifs
-- ou rôles gratuits (supporter/club). La vérification d'abonnement
-- effective sera renforcée via Edge Function au Sprint 4.
create policy "posts_read" on posts for select to authenticated using (true);
create policy "posts_insert" on posts for insert to authenticated
  with check (author_id = auth.uid());
create policy "posts_delete_own" on posts for delete to authenticated
  using (author_id = auth.uid());

-- Stories : lecture publique, publication soi-même, suppression auto après 24h
create policy "stories_read" on stories for select to authenticated
  using (created_at > now() - interval '24 hours');
create policy "stories_insert" on stories for insert to authenticated
  with check (user_id = auth.uid());
create policy "stories_delete_own" on stories for delete to authenticated
  using (user_id = auth.uid());

-- Conversations : uniquement les participants
create policy "conv_participants_read" on conversation_participants
  for select to authenticated using (user_id = auth.uid());
create policy "conv_participants_insert" on conversation_participants
  for insert to authenticated with check (user_id = auth.uid());

create policy "messages_read" on messages for select to authenticated
  using (exists (
    select 1 from conversation_participants cp
    where cp.conversation_id = messages.conversation_id
      and cp.user_id = auth.uid()
  ));
create policy "messages_insert" on messages for insert to authenticated
  with check (sender_id = auth.uid() and exists (
    select 1 from conversation_participants cp
    where cp.conversation_id = messages.conversation_id
      and cp.user_id = auth.uid()
  ));

-- Sondages : lecture pour tous ; vote = 1 par utilisateur (pk + policy)
create policy "polls_read" on polls for select to authenticated using (true);
create policy "poll_options_read" on poll_options for select to authenticated using (true);
create policy "poll_votes_read" on poll_votes for select to authenticated using (true);
create policy "poll_votes_insert" on poll_votes for insert to authenticated
  with check (user_id = auth.uid());

-- Admin : tout pour super_admin
create policy "news_admin" on news for all to authenticated
  using (my_role() = 'super_admin') with check (my_role() = 'super_admin');
create policy "news_read" on news for select to authenticated using (true);
create policy "subs_read_own" on subscriptions for select to authenticated
  using (user_id = auth.uid() or my_role() = 'super_admin');
create policy "subs_insert_own" on subscriptions for insert to authenticated
  with check (user_id = auth.uid());

-- ════════════════════════════════════════════════════════════════════
-- Storage buckets (à créer aussi dans Dashboard → Storage)
--   avatars/   — avatars utilisateurs
--   posts/     — photos/vidéos du feed
--   stories/   — stories 24h
-- ════════════════════════════════════════════════════════════════════
insert into storage.buckets (id, name, public) values
  ('avatars', 'avatars', true),
  ('posts', 'posts', true),
  ('stories', 'stories', true);

-- Règle : les fichiers doivent être stockés sous un dossier nommé
-- par l'UUID de l'utilisateur : posts/<uid>/video.mp4
create policy "avatars_public" on storage.objects for select using (bucket_id = 'avatars');
create policy "avatars_write" on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text);
create policy "posts_public" on storage.objects for select using (bucket_id = 'posts');
create policy "posts_write" on storage.objects for insert to authenticated
  with check (bucket_id = 'posts'
    and (storage.foldername(name))[1] = auth.uid()::text);
create policy "stories_public" on storage.objects for select using (bucket_id = 'stories');
create policy "stories_write" on storage.objects for insert to authenticated
  with check (bucket_id = 'stories'
    and (storage.foldername(name))[1] = auth.uid()::text);
