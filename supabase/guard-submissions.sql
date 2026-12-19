-- Guard rails for public.submissions. APPLIED 2026-12-19 to the Burlington Beaches Supabase project (one transaction, verified).
-- The table currently accepts any insert from the public anon key: no shape checks, no rate limit.
-- Everything below is additive. Constraints are NOT VALID, so existing rows are left alone. Works with the extension as shipped (v0.3.0).
-- What it cannot stop: someone minting fresh user_tokens. That needs the gateway (server-side IP rate limit) described in the PR notes.

-- 1. Shape checks
alter table public.submissions
  add constraint submissions_name_sane check (
    char_length(name) between 1 and 40 and name ~ '[[:alpha:]]' and name !~* '(https?:|www\.|@)'
  ) not valid,
  add constraint submissions_language_sane check (language ~ '^[a-z]{2,3}$') not valid,
  add constraint submissions_token_uuid check (
    user_token ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
  ) not valid,
  add constraint submissions_cvd_known check (
    cvd_type is null or cvd_type in ('none', 'unknown', 'red-green', 'blue-yellow', 'complete')
  ) not valid,
  add constraint submissions_chip_known check (color_hex in (
    '#4d9bda', '#9ad5d1', '#dc4800', '#4a2347', '#82dbc0', '#f8bf91', '#5ba800', '#891c42',
    '#91511b', '#003167', '#023838', '#dfcd00', '#003b26', '#033646', '#e3bfe2', '#cacaca',
    '#ec7059', '#353220', '#39a0c6', '#009018', '#e56f92', '#f9e68e', '#9769ae', '#55471e',
    '#006d78', '#00498d', '#f6e2d7', '#d4799c', '#58c394', '#bb6400', '#9ad5d6', '#c67db6',
    '#81c147', '#0084bc', '#fe927c', '#003b2f', '#6697db', '#ac3363', '#246f2a', '#00a5ba',
    '#940816', '#b09300', '#003459', '#f1e2e3', '#1faa64', '#7b7b7b', '#163826', '#c88900',
    '#66bcc9', '#46254a', '#634208', '#d5ecd1', '#861e4e', '#3a6e14', '#00a6b1', '#febba1',
    '#005360', '#927900', '#d3c5df', '#003743', '#8b1d2b', '#958ec8', '#ee989a', '#0066a4',
    '#d4467b', '#f3e4ca', '#89dbb2', '#cd7bab', '#666412', '#c9c8e3', '#60112e', '#007452',
    '#67317b', '#a0d2df', '#1c3720', '#ca5a00', '#008b98', '#eabddd', '#484848', '#006aa2',
    '#7fa100', '#36c3b6', '#fae4ac', '#febaab', '#008f5f', '#eb95c4', '#303324', '#973f8b',
    '#272727', '#00383b', '#aab900', '#f5e3ce', '#006d8f', '#3c2f21', '#cfeddb', '#edc800',
    '#503b87', '#bc1e47', '#bea7cf', '#9ad6cc', '#822158', '#a4aed9', '#6d6212', '#76b9d3',
    '#874a8c', '#edea8c', '#e8e4ee', '#ccede3', '#4c5ab1', '#eaa200', '#404d25', '#d7456b',
    '#383120', '#005359', '#8b1b37', '#a6d1e1', '#4a2917', '#f293b6', '#00ab8a', '#e3e5f0',
    '#f46c2f', '#007438', '#006c7d', '#b6d744', '#f07000', '#ec99a2', '#063833', '#d5d000',
    '#f2e2e1', '#4c4a1d', '#6f2d75', '#b53100', '#005637', '#4c281d', '#a03a7f', '#00a7a7',
    '#2e511b', '#69b8e4', '#cfc6e2', '#004f7d', '#f3f3f3', '#c3c9e5', '#97be00', '#382760',
    '#47c3a4', '#cfad00', '#02a893', '#bc2134', '#93dc88', '#492057', '#ef9892', '#d19fd1',
    '#239fd7', '#616161', '#594620', '#00755a', '#683f11', '#dfe6f0', '#febe72', '#f7bac6',
    '#4fc39c', '#b91f56', '#007177', '#0081cd', '#5d6618', '#003755', '#b7a9d3', '#00593c',
    '#0785ac', '#003740', '#546921', '#dde7f0', '#e96e84', '#ffbd00', '#9bd4db', '#ec6e6a',
    '#e4ec8e', '#004c8c', '#62131d', '#00ab77', '#bb8f00', '#5e1336', '#795d1a', '#7e4e94',
    '#ae6c00', '#64bdc3', '#f59c00', '#0087a8', '#a4cff5', '#f5bbcd', '#00716e', '#8c6db5',
    '#b9b500', '#621126', '#4a8a0b', '#7fdbc6', '#aa88bf', '#333222', '#d1ecd6', '#6dbad0',
    '#fdbab3', '#009246', '#bd5697', '#472b12', '#6656a0', '#dbebcc', '#c55286', '#a67100',
    '#005452', '#57201a', '#19a2c2', '#ff9500', '#afabd7', '#c5d500', '#d99dc9', '#464c20',
    '#fbbab9', '#9d9a00', '#ccede0', '#6976be', '#ccece9', '#745199', '#009072', '#eee2e8',
    '#8a7c00', '#005265', '#2e3326', '#003657', '#85dbb9', '#f3e2df', '#a265a6', '#736015',
    '#8792cb', '#007448', '#0162b2', '#909d00', '#fcbc99', '#008c8e', '#e999ac', '#79340e',
    '#ece3eb', '#f3e88c', '#5c143c', '#d3eaef', '#ba2821', '#00a79e', '#7e71ba', '#22371a',
    '#00544b', '#43235b', '#7fde9c', '#f1e2e4', '#3fc3ac', '#8cb2e8', '#3a3020', '#eb6d77',
    '#004f6e', '#c4b100', '#882511', '#dfecac', '#db7e15', '#e7e4ef', '#959595', '#adcfe4',
    '#00562d', '#9e4910', '#5a1641', '#48c67b', '#b45aa4', '#d28400', '#003b2b', '#d9e8f0',
    '#be80c0', '#e5e5e5', '#a79700', '#a73570', '#00516a', '#fb956d', '#373e97', '#698518',
    '#007264', '#32ab35', '#6d3c19', '#ceebeb', '#f0bcd5', '#e5e4ef', '#9a760e', '#da4836',
    '#64bebb', '#f6e2d2', '#337dce', '#fabac0', '#cdedde', '#d6e9ef', '#7f5a21', '#5e3581',
    '#fec200', '#da464a', '#009069', '#afafaf', '#00907c', '#f4e2dd', '#afccf7', '#768201',
    '#571848', '#9cdc5e', '#0089a0', '#a18bc5', '#50491d', '#00ab81', '#006a93', '#313131',
    '#272870', '#f0e2e6', '#69c360', '#008c86', '#7d2463', '#f7985f', '#ede3e9', '#817f00',
    '#d9445d', '#7db5e7', '#005644', '#f5e2db', '#76296e', '#dba800', '#d0eaed', '#215227',
    '#8b550e', '#ccece5'
  )) not valid;

-- 2. Rate limits. Heaviest real use so far: 11 answers in a minute, 907 answers from one person over seven months.
create index if not exists idx_submissions_token_time on public.submissions (user_token, created_at);
create index if not exists idx_submissions_time on public.submissions (created_at);

create or replace function public.guard_submission() returns trigger
language plpgsql as $$
begin
  if (select count(*) from public.submissions where user_token = new.user_token and created_at > now() - interval '1 minute') >= 20 then
    raise exception 'too many answers, slow down' using errcode = '54000';
  end if;
  if (select count(*) from public.submissions where user_token = new.user_token and created_at > now() - interval '1 day') >= 400 then
    raise exception 'daily limit reached' using errcode = '54000';
  end if;
  -- Circuit breaker across everyone. Normal traffic is a few answers a minute.
  if (select count(*) from public.submissions where created_at > now() - interval '1 minute') >= 120 then
    raise exception 'busy, try again shortly' using errcode = '54000';
  end if;
  return new;
end $$;

create trigger guard_submission before insert on public.submissions
  for each row execute function public.guard_submission();

-- Rollback:
--   drop trigger guard_submission on public.submissions; drop function public.guard_submission();
--   alter table public.submissions drop constraint submissions_name_sane, drop constraint submissions_language_sane,
--     drop constraint submissions_token_uuid, drop constraint submissions_cvd_known, drop constraint submissions_chip_known;
