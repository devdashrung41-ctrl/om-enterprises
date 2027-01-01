-- OM ENTERPRISES: authenticated customer enquiry submission
-- Apply after supabase/schema.sql. Customers can submit their selected catalogue
-- requirements in one transaction; prices and stock are not accepted from browser input.
create or replace function public.submit_customer_enquiry(
  p_customer_name text,
  p_email text,
  p_phone text,
  p_organisation text,
  p_message text,
  p_items jsonb
) returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_enquiry_id uuid;
  v_item jsonb;
  v_name text;
  v_qty integer;
begin
  if v_user_id is null then
    raise exception 'Please sign in before submitting an account enquiry.';
  end if;
  if nullif(trim(p_customer_name), '') is null then
    raise exception 'Customer name is required.';
  end if;
  if nullif(trim(p_phone), '') is null then
    raise exception 'Contact number is required.';
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) < 1 or jsonb_array_length(p_items) > 100 then
    raise exception 'Add between 1 and 100 catalogue items.';
  end if;
  insert into public.customer_enquiries(user_id, customer_name, email, phone, organisation, message)
  values (v_user_id, left(trim(p_customer_name),120), nullif(left(trim(coalesce(p_email,'')),254),''),
          left(trim(p_phone),40), nullif(left(trim(coalesce(p_organisation,'')),180),''),
          left(trim(coalesce(p_message,'')),4000))
  returning id into v_enquiry_id;
  for v_item in select value from jsonb_array_elements(p_items)
  loop
    v_name := left(trim(coalesce(v_item->>'name','')),180);
    begin
      v_qty := (v_item->>'quantity')::integer;
    exception when others then
      raise exception 'Each item needs a valid quantity.';
    end;
    if v_name = '' or v_qty < 1 or v_qty > 100000 then
      raise exception 'Each item needs a name and a quantity from 1 to 100000.';
    end if;
    insert into public.enquiry_items(enquiry_id, product_name, quantity, specifications)
    values (v_enquiry_id, v_name, v_qty, null);
  end loop;
  return v_enquiry_id;
end;
$$;
revoke all on function public.submit_customer_enquiry(text,text,text,text,text,jsonb) from public;
grant execute on function public.submit_customer_enquiry(text,text,text,text,text,jsonb) to authenticated;
