-- Finanzax V5 — Supabase SQL
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text,
 created_at timestamptz not null default now()
);

create table if not exists public.transactions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 type text not null check(type in ('income','expense')),
 transaction_date date not null default current_date,
 concept text not null,
 category text not null,
 amount numeric(14,2) not null check(amount>0),
 payment_method text,
 notes text,
 created_at timestamptz not null default now()
);

create index if not exists transactions_user_date_idx
on public.transactions(user_id, transaction_date desc);

create table if not exists public.savings_goals (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 percentage numeric(5,2) not null default 5.00 check(percentage between 0 and 100),
 month date not null,
 created_at timestamptz not null default now(),
 unique(user_id,month)
);

alter table public.profiles enable row level security;
alter table public.transactions enable row level security;
alter table public.savings_goals enable row level security;

drop policy if exists profiles_own on public.profiles;
drop policy if exists transactions_own on public.transactions;
drop policy if exists savings_own on public.savings_goals;

create policy profiles_own on public.profiles for all
using(auth.uid()=id) with check(auth.uid()=id);

create policy transactions_own on public.transactions for all
using(auth.uid()=user_id) with check(auth.uid()=user_id);

create policy savings_own on public.savings_goals for all
using(auth.uid()=user_id) with check(auth.uid()=user_id);
