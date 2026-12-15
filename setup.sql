create table reservations(id bigint generated always as identity primary key,
 reference text unique not null default 'FF-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,8)),
 name text not null check(length(name) between 2 and 80), email text not null check(email like '%_@_%.__%' and length(email)<=120),
 phone text not null check(phone ~ '^[0-9+ ]{10,15}$'), reservation_date date not null, reservation_time time not null check(reservation_time>='09:00'),
 guests int not null check(guests between 1 and 50),
 type text not null check(type in('Restaurant dining','Lounge experience','Birthday celebration','Special occasion','Other')),
 notes text check(length(notes)<=500), status text not null default 'Pending' check(status in('Pending','Confirmed','Cancelled')),
 created_at timestamptz not null default now());
create table staff(user_id uuid primary key references auth.users);
alter table reservations enable row level security; alter table staff enable row level security;
create policy own on staff for select to authenticated using(user_id=auth.uid());
create policy sread on reservations for select to authenticated using(exists(select 1 from staff where user_id=auth.uid()));
create policy supd on reservations for update to authenticated using(exists(select 1 from staff where user_id=auth.uid()));
revoke update on reservations from authenticated; grant update(status) on reservations to authenticated;
create function book(p_name text,p_email text,p_phone text,p_date date,p_time time,p_guests int,p_type text,p_notes text)
returns text language plpgsql security definer set search_path=public as $$
declare r text; begin
 if p_date < (now() at time zone 'Africa/Johannesburg')::date then raise exception 'Choose a future date'; end if;
 if (select count(*) from reservations where (phone=p_phone or email=p_email) and created_at>now()-interval '1 day')>=3
  or (select count(*) from reservations where created_at>now()-interval '1 hour')>=40 then raise exception 'Too many requests, please call us'; end if;
 insert into reservations(name,email,phone,reservation_date,reservation_time,guests,type,notes)
 values(p_name,p_email,p_phone,p_date,p_time,p_guests,p_type,p_notes) returning reference into r; return r; end $$;
