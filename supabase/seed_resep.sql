-- =========================================================
-- Menumi: 55 Resep Masakan Indonesia dengan Gambar & Metadata
-- Jalankan di Supabase Dashboard > SQL Editor (setelah schema.sql).
-- 100% aman dijalankan ulang:
--   - 30 resep lama akan di-backfill image_url, category, tags, suitable_meal_types
--     bila masih kosong.
--   - 25 resep baru ditambahkan tanpa membuat duplikat.
-- =========================================================
begin;

-- 1. Nasi Goreng Telur
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=600&q=80',
  category = 'Olahan Nasi & Mie',
  tags = array['Olahan Nasi', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Favorit'],
  suitable_meal_types = array['breakfast', 'lunch', 'dinner']
where title = 'Nasi Goreng Telur'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Nasi Goreng Telur', 'Nasi goreng rumahan yang cepat dan gurih.',
    'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=600&q=80',
    15, 2,
    array['Iris bawang dan cabai.', 'Tumis sampai harum.', 'Masukkan telur lalu orak-arik sampai matang.', 'Masukkan nasi, kecap manis, dan garam, aduk rata.'],
    'Olahan Nasi & Mie',
    array['Olahan Nasi', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Favorit'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Nasi Goreng Telur')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '2 piring'),
  ('telur', '2 butir'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '2 siung'),
  ('cabai rawit', '3 buah'),
  ('kecap manis', '2 sdm'),
  ('garam', 'secukupnya'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 2. Telur Dadar Daun Bawang
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['breakfast', 'lunch']
where title = 'Telur Dadar Daun Bawang'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Telur Dadar Daun Bawang', 'Dadar gurih untuk lauk cepat.',
    'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=600&q=80',
    10, 2,
    array['Iris daun bawang dan bawang merah.', 'Kocok telur dengan irisan dan garam.', 'Dadar dengan api sedang sampai kedua sisi matang.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Telur Dadar Daun Bawang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('telur', '3 butir'),
  ('daun bawang', '1 batang'),
  ('bawang merah', '2 siung'),
  ('garam', '1/2 sdt'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 3. Telur Balado
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Menu Hemat Anak Kos', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Telur Balado'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Telur Balado', 'Telur rebus dengan sambal merah.',
    'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=600&q=80',
    30, 3,
    array['Rebus telur 10 menit lalu kupas.', 'Goreng sebentar sampai berkulit.', 'Haluskan cabai, bawang, dan tomat.', 'Tumis bumbu sampai matang, beri garam dan gula.', 'Masukkan telur dan aduk.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Menu Hemat Anak Kos', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Telur Balado')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('telur', '6 butir'),
  ('cabai merah', '6 buah'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '2 siung'),
  ('tomat', '1 buah'),
  ('garam', '1 sdt'),
  ('gula', '1/2 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 4. Tempe Orek
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Menu Hemat Anak Kos', 'Favorit'],
  suitable_meal_types = array['breakfast', 'lunch', 'dinner']
where title = 'Tempe Orek'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tempe Orek', 'Tempe manis pedas yang awet.',
    'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=600&q=80',
    25, 3,
    array['Potong tempe kecil lalu goreng setengah kering.', 'Tumis bawang, cabai, lengkuas, dan daun salam.', 'Tambahkan kecap, garam, dan sedikit air.', 'Masukkan tempe, masak sampai meresap.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Menu Hemat Anak Kos', 'Favorit'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tempe Orek')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tempe', '1 papan'),
  ('cabai merah', '3 buah'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '2 siung'),
  ('kecap manis', '3 sdm'),
  ('lengkuas', '2 cm'),
  ('daun salam', '2 lembar'),
  ('garam', 'secukupnya'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 5. Tempe Goreng Bawang
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Tempe Goreng Bawang'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tempe Goreng Bawang', 'Tempe gurih berbumbu bawang.',
    'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
    20, 3,
    array['Potong tempe.', 'Haluskan bawang putih, ketumbar, dan garam lalu larutkan dengan air.', 'Rendam tempe 10 menit.', 'Goreng sampai kuning kecokelatan.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tempe Goreng Bawang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tempe', '1 papan'),
  ('bawang putih', '3 siung'),
  ('ketumbar', '1 sdt'),
  ('garam', '1 sdt'),
  ('air', '100 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 6. Tahu Goreng Kecap
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Makanan Diet'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Tahu Goreng Kecap'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tahu Goreng Kecap', 'Tahu goreng dengan saus kecap pedas.',
    'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=600&q=80',
    20, 2,
    array['Goreng tahu sampai berkulit.', 'Iris cabai dan bawang merah.', 'Campur dengan kecap dan perasan jeruk.', 'Siramkan ke tahu.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Makanan Diet'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tahu Goreng Kecap')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '6 potong'),
  ('kecap manis', '3 sdm'),
  ('cabai rawit', '5 buah'),
  ('bawang merah', '3 siung'),
  ('jeruk limau', '1 buah'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 7. Tahu Telur
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['breakfast', 'lunch', 'dinner']
where title = 'Tahu Telur'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tahu Telur', 'Tahu dalam dadar telur gurih.',
    'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?auto=format&fit=crop&w=600&q=80',
    20, 2,
    array['Goreng tahu lalu potong dadu.', 'Kocok telur dengan daun bawang dan garam.', 'Campur tahu lalu dadar.', 'Sajikan dengan kecap dan bawang putih goreng.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tahu Telur')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '4 potong'),
  ('telur', '3 butir'),
  ('daun bawang', '1 batang'),
  ('kecap manis', '2 sdm'),
  ('bawang putih', '1 siung'),
  ('garam', '1/2 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 8. Sayur Bayam Jagung
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Sayur Bayam Jagung'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sayur Bayam Jagung', 'Sayur bening segar rendah kalori.',
    'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
    20, 4,
    array['Didihkan air dengan bawang merah dan temu kunci.', 'Masukkan jagung, rebus sampai empuk.', 'Masukkan bayam, garam, dan gula.', 'Masak 2 menit lalu angkat.'],
    'Sayur & Kuah Segar',
    array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sayur Bayam Jagung')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('bayam', '2 ikat'),
  ('jagung', '1 buah'),
  ('bawang merah', '4 siung'),
  ('temu kunci', '2 cm'),
  ('garam', '1 sdt'),
  ('gula', '1 sdt'),
  ('air', '1 liter')
) as v(name, qty);

-- 9. Sop Ayam
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1604908177453-7462950a6a33?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Menu Kentang', 'Menu Wortel', 'Tinggi Protein', 'Rendah Kalori', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Sop Ayam'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sop Ayam', 'Sop ayam hangat dengan wortel dan kentang.',
    'https://images.unsplash.com/photo-1604908177453-7462950a6a33?auto=format&fit=crop&w=600&q=80',
    45, 4,
    array['Rebus ayam dan buang busanya.', 'Tumis bawang putih lalu masukkan ke kaldu.', 'Masukkan kentang dan wortel.', 'Bumbui, masak sampai ayam matang.', 'Tambahkan daun bawang dan seledri.'],
    'Sayur & Kuah Segar',
    array['Menu Kentang', 'Menu Wortel', 'Tinggi Protein', 'Rendah Kalori', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sop Ayam')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '500 gr'),
  ('wortel', '2 buah'),
  ('kentang', '2 buah'),
  ('daun bawang', '1 batang'),
  ('seledri', '2 batang'),
  ('bawang putih', '4 siung'),
  ('merica', '1/2 sdt'),
  ('garam', 'secukupnya'),
  ('air', '1.5 liter')
) as v(name, qty);

-- 10. Ayam Goreng Bumbu Kuning
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Ayam Goreng Bumbu Kuning'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ayam Goreng Bumbu Kuning', 'Ayam goreng berbumbu meresap.',
    'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80',
    60, 4,
    array['Potong ayam.', 'Haluskan bawang, kunyit, dan ketumbar.', 'Ungkep ayam dengan bumbu, serai, daun salam, dan air sampai matang.', 'Goreng sampai kecokelatan.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ayam Goreng Bumbu Kuning')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '1 ekor'),
  ('bawang merah', '6 siung'),
  ('bawang putih', '4 siung'),
  ('kunyit', '3 cm'),
  ('ketumbar', '1 sdm'),
  ('serai', '2 batang'),
  ('daun salam', '2 lembar'),
  ('garam', '2 sdt'),
  ('air', '500 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 11. Ayam Kecap
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Ayam Kecap'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ayam Kecap', 'Ayam manis gurih favorit keluarga.',
    'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=600&q=80',
    45, 4,
    array['Goreng ayam setengah matang.', 'Tumis bawang sampai harum.', 'Masukkan ayam, kecap, merica, garam, dan air.', 'Masak sampai ayam matang dan kuah mengental.', 'Tambahkan tomat.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ayam Kecap')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '500 gr'),
  ('kecap manis', '4 sdm'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('bawang bombay', '1 buah'),
  ('tomat', '1 buah'),
  ('merica', '1/2 sdt'),
  ('garam', 'secukupnya'),
  ('air', '200 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 12. Soto Ayam
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Tinggi Protein', 'Favorit', 'Rendah Kalori'],
  suitable_meal_types = array['breakfast', 'lunch', 'dinner']
where title = 'Soto Ayam'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Soto Ayam', 'Soto kuah kuning harum serai dan daun jeruk.',
    'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=600&q=80',
    60, 5,
    array['Rebus ayam sampai matang lalu suwir.', 'Tumis bumbu halus dengan serai dan daun jeruk.', 'Masukkan ke kaldu dan beri garam.', 'Rebus telur, seduh soun dan tauge.', 'Tata dalam mangkuk lalu siram kuah.'],
    'Sayur & Kuah Segar',
    array['Tinggi Protein', 'Favorit', 'Rendah Kalori'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Soto Ayam')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '500 gr'),
  ('tauge', '100 gr'),
  ('soun', '1 bungkus'),
  ('telur', '3 butir'),
  ('bawang merah', '6 siung'),
  ('bawang putih', '4 siung'),
  ('kunyit', '3 cm'),
  ('serai', '2 batang'),
  ('daun jeruk', '3 lembar'),
  ('daun bawang', '1 batang'),
  ('garam', 'secukupnya'),
  ('air', '2 liter')
) as v(name, qty);

-- 13. Capcay Kuah
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Makanan Diet', 'Menu Wortel', 'Rendah Kalori'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Capcay Kuah'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Capcay Kuah', 'Aneka sayur segar dalam kuah kental.',
    'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=600&q=80',
    25, 3,
    array['Tumis bawang putih.', 'Masukkan bakso dan wortel, beri air.', 'Masukkan kembang kol dan sawi.', 'Bumbui lalu kentalkan dengan larutan maizena.'],
    'Sayur & Kuah Segar',
    array['Makanan Diet', 'Menu Wortel', 'Rendah Kalori'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Capcay Kuah')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('wortel', '1 buah'),
  ('kembang kol', '150 gr'),
  ('sawi', '1 ikat'),
  ('bakso', '8 buah'),
  ('bawang putih', '4 siung'),
  ('saus tiram', '2 sdm'),
  ('tepung maizena', '1 sdm'),
  ('garam', 'secukupnya'),
  ('air', '400 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 14. Tumis Kangkung
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Hemat & Praktis Harian',
  tags = array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Tumis Kangkung'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tumis Kangkung', 'Tumisan cepat dan renyah.',
    'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80',
    10, 2,
    array['Siangi dan cuci kangkung.', 'Tumis bawang dan cabai.', 'Masukkan kangkung dan saus tiram.', 'Masak cepat dengan api besar.'],
    'Menu Hemat & Praktis Harian',
    array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tumis Kangkung')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kangkung', '2 ikat'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '3 siung'),
  ('cabai merah', '2 buah'),
  ('saus tiram', '1 sdm'),
  ('garam', 'secukupnya'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 15. Tumis Buncis Wortel
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1543339308-43e59d6b73a6?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Hemat & Praktis Harian',
  tags = array['Makanan Diet', 'Menu Wortel', 'Rendah Kalori', 'Cepat & Praktis'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Tumis Buncis Wortel'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tumis Buncis Wortel', 'Sayur tumis sederhana dan sehat.',
    'https://images.unsplash.com/photo-1543339308-43e59d6b73a6?auto=format&fit=crop&w=600&q=80',
    15, 3,
    array['Iris buncis dan wortel.', 'Tumis bawang.', 'Masukkan wortel, buncis, dan air.', 'Bumbui, masak sampai empuk.'],
    'Menu Hemat & Praktis Harian',
    array['Makanan Diet', 'Menu Wortel', 'Rendah Kalori', 'Cepat & Praktis'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tumis Buncis Wortel')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('buncis', '200 gr'),
  ('wortel', '1 buah'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '2 siung'),
  ('garam', '1 sdt'),
  ('gula', '1/2 sdt'),
  ('air', '50 ml'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 16. Sayur Asem
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1476718406336-bb5a9690ee2a?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Makanan Diet', 'Rendah Kalori', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Sayur Asem'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sayur Asem', 'Sayur asam segar khas nusantara.',
    'https://images.unsplash.com/photo-1476718406336-bb5a9690ee2a?auto=format&fit=crop&w=600&q=80',
    40, 5,
    array['Rebus air dengan kacang tanah dan jagung.', 'Masukkan bumbu halus dan daun salam.', 'Masukkan labu siam dan kacang panjang.', 'Tambahkan asam jawa, gula merah, dan garam.'],
    'Sayur & Kuah Segar',
    array['Makanan Diet', 'Rendah Kalori', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sayur Asem')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('jagung', '1 buah'),
  ('kacang panjang', '100 gr'),
  ('labu siam', '1 buah'),
  ('kacang tanah', '50 gr'),
  ('asam jawa', '2 sdm'),
  ('bawang merah', '5 siung'),
  ('cabai merah', '3 buah'),
  ('daun salam', '2 lembar'),
  ('gula merah', '2 sdm'),
  ('garam', 'secukupnya'),
  ('air', '1.5 liter')
) as v(name, qty);

-- 17. Sayur Lodeh
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1548943487-a2e4e43b4853?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Tanpa Daging', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Sayur Lodeh'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sayur Lodeh', 'Sayur santan gurih.',
    'https://images.unsplash.com/photo-1548943487-a2e4e43b4853?auto=format&fit=crop&w=600&q=80',
    40, 5,
    array['Didihkan air dengan bumbu halus, lengkuas, dan daun salam.', 'Masukkan labu siam dan tempe.', 'Masukkan terong dan kacang panjang.', 'Tuang santan, aduk perlahan sampai matang.'],
    'Sayur & Kuah Segar',
    array['Tanpa Daging', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sayur Lodeh')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('terong', '2 buah'),
  ('labu siam', '1 buah'),
  ('kacang panjang', '100 gr'),
  ('tempe', '1/2 papan'),
  ('santan', '500 ml'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('lengkuas', '2 cm'),
  ('daun salam', '2 lembar'),
  ('garam', 'secukupnya'),
  ('gula', '1 sdt'),
  ('air', '500 ml')
) as v(name, qty);

-- 18. Perkedel Kentang
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1518013431117-eb1465fa5752?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Hemat & Praktis Harian',
  tags = array['Menu Kentang', 'Snack', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Perkedel Kentang'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Perkedel Kentang', 'Perkedel lembut berbumbu bawang goreng.',
    'https://images.unsplash.com/photo-1518013431117-eb1465fa5752?auto=format&fit=crop&w=600&q=80',
    40, 4,
    array['Goreng kentang lalu haluskan.', 'Campur bawang goreng, seledri, merica, dan garam.', 'Bentuk bulat pipih.', 'Celup telur lalu goreng.'],
    'Menu Hemat & Praktis Harian',
    array['Menu Kentang', 'Snack', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Perkedel Kentang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kentang', '500 gr'),
  ('telur', '1 butir'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '2 siung'),
  ('seledri', '2 batang'),
  ('merica', '1/2 sdt'),
  ('garam', '1 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 19. Bakwan Sayur
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=600&q=80',
  category = 'Cobain Bikin Snack Ini!',
  tags = array['Snack', 'Menu Wortel', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['breakfast', 'lunch']
where title = 'Bakwan Sayur'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Bakwan Sayur', 'Gorengan sayur renyah.',
    'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=600&q=80',
    30, 4,
    array['Iris sayuran.', 'Campur tepung, bumbu halus, dan air.', 'Masukkan sayuran.', 'Goreng per sendok sampai keemasan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Menu Wortel', 'Menu Hemat Anak Kos'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Bakwan Sayur')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tepung terigu', '200 gr'),
  ('wortel', '1 buah'),
  ('kol', '150 gr'),
  ('daun bawang', '2 batang'),
  ('bawang putih', '3 siung'),
  ('merica', '1/2 sdt'),
  ('garam', '1 sdt'),
  ('air', '250 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 20. Mie Goreng Jawa
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=600&q=80',
  category = 'Olahan Nasi & Mie',
  tags = array['Cepat & Praktis', 'Menu Hemat Anak Kos', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Mie Goreng Jawa'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Mie Goreng Jawa', 'Mie goreng manis gurih.',
    'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=600&q=80',
    20, 2,
    array['Rebus mie lalu tiriskan.', 'Tumis bawang.', 'Orak-arik telur.', 'Masukkan sayur, mie, kecap, dan garam.'],
    'Olahan Nasi & Mie',
    array['Cepat & Praktis', 'Menu Hemat Anak Kos', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Mie Goreng Jawa')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('mie telur', '200 gr'),
  ('telur', '2 butir'),
  ('sawi', '1 ikat'),
  ('kol', '100 gr'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '3 siung'),
  ('kecap manis', '3 sdm'),
  ('garam', 'secukupnya'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 21. Bihun Goreng
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1552611052-33e04de081de?auto=format&fit=crop&w=600&q=80',
  category = 'Olahan Nasi & Mie',
  tags = array['Menu Wortel', 'Menu Hemat Anak Kos', 'Cepat & Praktis'],
  suitable_meal_types = array['breakfast', 'lunch', 'dinner']
where title = 'Bihun Goreng'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Bihun Goreng', 'Bihun goreng dengan sayur.',
    'https://images.unsplash.com/photo-1552611052-33e04de081de?auto=format&fit=crop&w=600&q=80',
    25, 3,
    array['Rendam bihun sampai lunak.', 'Tumis bawang lalu orak-arik telur.', 'Masukkan wortel dan sawi.', 'Masukkan bihun dan bumbu, aduk rata.'],
    'Olahan Nasi & Mie',
    array['Menu Wortel', 'Menu Hemat Anak Kos', 'Cepat & Praktis'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Bihun Goreng')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('bihun', '200 gr'),
  ('telur', '2 butir'),
  ('wortel', '1 buah'),
  ('sawi', '1 ikat'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '3 siung'),
  ('kecap manis', '2 sdm'),
  ('garam', 'secukupnya'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 22. Sambal Goreng Kentang
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Menu Kentang', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Sambal Goreng Kentang'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sambal Goreng Kentang', 'Kentang pedas manis.',
    'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=600&q=80',
    35, 4,
    array['Potong dadu kentang lalu goreng.', 'Tumis bumbu halus dan daun salam.', 'Beri gula merah dan garam.', 'Masukkan kentang.'],
    'Menu Utama Harian',
    array['Menu Kentang', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sambal Goreng Kentang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kentang', '500 gr'),
  ('cabai merah', '5 buah'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('daun salam', '2 lembar'),
  ('gula merah', '1 sdm'),
  ('garam', 'secukupnya'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 23. Terong Balado
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Hemat & Praktis Harian',
  tags = array['Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Terong Balado'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Terong Balado', 'Terong dengan sambal balado.',
    'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
    20, 3,
    array['Potong terong lalu goreng sebentar.', 'Haluskan cabai, bawang, dan tomat.', 'Tumis sambal sampai matang.', 'Campur dengan terong.'],
    'Menu Hemat & Praktis Harian',
    array['Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Terong Balado')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('terong', '3 buah'),
  ('cabai merah', '5 buah'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '2 siung'),
  ('tomat', '1 buah'),
  ('garam', '1 sdt'),
  ('gula', '1/2 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 24. Ikan Goreng Sambal Tomat
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Ikan Goreng Sambal Tomat'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ikan Goreng Sambal Tomat', 'Ikan goreng renyah dengan sambal segar.',
    'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=600&q=80',
    35, 3,
    array['Lumuri ikan dengan jeruk nipis.', 'Balur dengan kunyit, bawang putih, dan garam halus.', 'Goreng sampai matang.', 'Goreng cabai, tomat, dan bawang merah lalu ulek.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ikan Goreng Sambal Tomat')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ikan', '3 ekor'),
  ('jeruk nipis', '1 buah'),
  ('kunyit', '2 cm'),
  ('bawang putih', '2 siung'),
  ('cabai rawit', '8 buah'),
  ('tomat', '2 buah'),
  ('bawang merah', '4 siung'),
  ('garam', 'secukupnya'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 25. Pepes Tahu
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Makanan Diet', 'Tinggi Protein', 'Rendah Kalori'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Pepes Tahu'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Pepes Tahu', 'Tahu kukus berbumbu harum kemangi.',
    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=600&q=80',
    45, 4,
    array['Haluskan tahu.', 'Campur telur, bumbu halus, dan kemangi.', 'Bungkus dengan daun pisang.', 'Kukus 25 menit.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Makanan Diet', 'Tinggi Protein', 'Rendah Kalori'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Pepes Tahu')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '8 potong'),
  ('telur', '1 butir'),
  ('daun kemangi', '1 ikat'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('cabai merah', '3 buah'),
  ('daun pisang', 'secukupnya'),
  ('garam', 'secukupnya')
) as v(name, qty);

-- 26. Sup Telur Tomat
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
  category = 'Sayur & Kuah Segar',
  tags = array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Tinggi Protein'],
  suitable_meal_types = array['breakfast', 'dinner']
where title = 'Sup Telur Tomat'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sup Telur Tomat', 'Sup hangat dan cepat rendah kalori.',
    'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
    15, 2,
    array['Tumis bawang putih dan tomat.', 'Tuang air sampai mendidih.', 'Masukkan kocokan telur sambil diaduk.', 'Bumbui dan beri daun bawang.'],
    'Sayur & Kuah Segar',
    array['Makanan Diet', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Tinggi Protein'],
    array['breakfast', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sup Telur Tomat')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('telur', '2 butir'),
  ('tomat', '2 buah'),
  ('bawang putih', '2 siung'),
  ('daun bawang', '1 batang'),
  ('garam', 'secukupnya'),
  ('merica', '1/4 sdt'),
  ('air', '600 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 27. Ayam Suwir Pedas
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Ayam Suwir Pedas'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ayam Suwir Pedas', 'Ayam suwir gurih pedas untuk lauk atau bekal.',
    'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?auto=format&fit=crop&w=600&q=80',
    40, 4,
    array['Rebus ayam sampai matang lalu suwir.', 'Tumis bumbu halus, serai, dan daun jeruk.', 'Masukkan ayam.', 'Masak sampai bumbu meresap.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ayam Suwir Pedas')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '500 gr'),
  ('cabai merah', '5 buah'),
  ('cabai rawit', '5 buah'),
  ('bawang merah', '6 siung'),
  ('bawang putih', '3 siung'),
  ('serai', '1 batang'),
  ('daun jeruk', '4 lembar'),
  ('garam', 'secukupnya'),
  ('gula', '1 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 28. Semur Daging
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
  category = 'Menu Utama Harian',
  tags = array['Menu Kentang', 'Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Semur Daging'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Semur Daging', 'Daging empuk berkuah kecap hangat.',
    'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
    100, 5,
    array['Potong daging.', 'Tumis bumbu halus.', 'Masukkan daging sampai berubah warna.', 'Tambahkan air dan kecap, masak sampai empuk.', 'Masukkan kentang dan tomat.'],
    'Menu Utama Harian',
    array['Menu Kentang', 'Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Semur Daging')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('daging sapi', '500 gr'),
  ('kentang', '2 buah'),
  ('kecap manis', '5 sdm'),
  ('bawang merah', '8 siung'),
  ('bawang putih', '4 siung'),
  ('pala', '1/2 sdt'),
  ('merica', '1 sdt'),
  ('tomat', '1 buah'),
  ('garam', 'secukupnya'),
  ('air', '1 liter'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 29. Gado-Gado
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
  category = 'Tanpa Daging Tapi Ada Protein!',
  tags = array['Makanan Diet', 'Tinggi Protein', 'Favorit'],
  suitable_meal_types = array['lunch', 'dinner']
where title = 'Gado-Gado'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Gado-Gado', 'Sayuran rebus dengan saus kacang gurih.',
    'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
    40, 4,
    array['Rebus sayuran dan telur.', 'Goreng tahu, tempe, dan kacang.', 'Haluskan kacang dengan cabai, bawang, gula merah, asam, garam, dan air.', 'Siram sayuran dengan saus.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Makanan Diet', 'Tinggi Protein', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Gado-Gado')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kacang tanah', '200 gr'),
  ('kangkung', '1 ikat'),
  ('tauge', '100 gr'),
  ('kol', '150 gr'),
  ('tahu', '4 potong'),
  ('tempe', '1/2 papan'),
  ('telur', '3 butir'),
  ('cabai rawit', '5 buah'),
  ('bawang putih', '2 siung'),
  ('gula merah', '2 sdm'),
  ('asam jawa', '1 sdm'),
  ('garam', 'secukupnya'),
  ('air', '200 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 30. Pisang Goreng
update public.recipes
set
  image_url = 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=600&q=80',
  category = 'Cobain Bikin Snack Ini!',
  tags = array['Snack', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
  suitable_meal_types = array['breakfast']
where title = 'Pisang Goreng'
  and (image_url is null or category is null or array_length(tags, 1) is null);

with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Pisang Goreng', 'Camilan manis renyah.',
    'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=600&q=80',
    20, 4,
    array['Campur tepung, gula, garam, dan air.', 'Kupas pisang.', 'Celup ke adonan.', 'Goreng sampai keemasan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['breakfast']
  where not exists (select 1 from public.recipes where title = 'Pisang Goreng')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('pisang', '6 buah'),
  ('tepung terigu', '150 gr'),
  ('gula', '1 sdm'),
  ('garam', '1/4 sdt'),
  ('air', '150 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- =========================================================
-- 25 Resep Baru (Total 55 Resep)
-- =========================================================

-- 31. Omelette Sayur Keju
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Omelette Sayur Keju', 'Telur dadar tebal berisi wortel parut, daun bawang, dan keju gurih.',
    'https://images.unsplash.com/photo-1510693206972-df098062cb71?auto=format&fit=crop&w=600&q=80',
    10, 2,
    array['Parut wortel dan iris tipis daun bawang serta bawang merah.', 'Kocok telur bersama sayuran, garam, dan merica.', 'Tuang ke wajan anti lengket berapi kecil.', 'Taburi keju parut, lipat dua saat bagian bawah matang, lalu angkat.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Makanan Diet', 'Menu Wortel', 'Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos', 'Favorit'],
    array['breakfast', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Omelette Sayur Keju')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('telur', '3 butir'),
  ('wortel', '1 buah'),
  ('daun bawang', '1 batang'),
  ('bawang merah', '2 siung'),
  ('keju', '30 gr'),
  ('garam', '1/2 sdt'),
  ('merica', '1/4 sdt'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 32. Tempe Bacem Manis
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tempe Bacem Manis', 'Tempe ungkep bumbu ketumbar, gula merah, dan kecap manis yang legit.',
    'https://images.unsplash.com/photo-1546069901-d5bfd2cbfb1f?auto=format&fit=crop&w=600&q=80',
    35, 4,
    array['Potong tempe agak tebal.', 'Haluskan bawang merah, bawang putih, dan ketumbar.', 'Rebus tempe dengan bumbu halus, daun salam, lengkuas, gula merah, kecap, dan air sampai menyusut.', 'Goreng sebentar hingga kecokelatan lalu sajikan.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Makanan Diet', 'Menu Hemat Anak Kos', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tempe Bacem Manis')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tempe', '1 papan'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('ketumbar', '1 sdt'),
  ('daun salam', '2 lembar'),
  ('lengkuas', '2 cm'),
  ('gula merah', '2 sdm'),
  ('kecap manis', '2 sdm'),
  ('garam', '1 sdt'),
  ('air', '400 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 33. Tahu Walik Crispy
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tahu Walik Crispy', 'Tahu pong dibalik dengan isian tapioka gurih daun bawang yang renyah.',
    'https://images.unsplash.com/photo-1562967914-608f82629710?auto=format&fit=crop&w=600&q=80',
    18, 3,
    array['Belah tahu pong lalu balik bagian dalam ke luar.', 'Campur tepung tapioka, bawang putih halus, daun bawang, garam, merica, dan sedikit air panas.', 'Isi setiap tahu dengan adonan tapioka.', 'Goreng dengan api sedang sampai renyah keemasan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch']
  where not exists (select 1 from public.recipes where title = 'Tahu Walik Crispy')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '10 potong'),
  ('tepung tapioka', '100 gr'),
  ('daun bawang', '1 batang'),
  ('bawang putih', '2 siung'),
  ('garam', '1/2 sdt'),
  ('merica', '1/4 sdt'),
  ('air', '80 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 34. Puding Coklat Rumahan
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Puding Coklat Rumahan', 'Puding coklat lembut dan dingin untuk camilan keluarga.',
    'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&w=600&q=80',
    15, 4,
    array['Campur agar-agar, gula pasir, dan coklat bubuk di panci.', 'Tuang susu cair sedikit demi sedikit sambil diaduk agar tidak menggumpal.', 'Masak dengan api sedang hingga mendidih.', 'Tuang ke cetakan, biarkan uap hilang lalu dinginkan di kulkas.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Cepat & Praktis', 'Favorit'],
    array['breakfast']
  where not exists (select 1 from public.recipes where title = 'Puding Coklat Rumahan')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('agar-agar', '1 bungkus'),
  ('susu', '700 ml'),
  ('gula', '4 sdm'),
  ('coklat bubuk', '2 sdm')
) as v(name, qty);

-- 35. Sosis Solo Gurih
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sosis Solo Gurih', 'Kulit dadar lembut berisi suwiran ayam berbumbu rempah gurih.',
    'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=600&q=80',
    35, 6,
    array['Rebus ayam lalu suwir halus.', 'Tumis bawang putih, ketumbar, dan garam, masukkan ayam suwir serta sedikit santan sampai kering.', 'Buat kulit dadar tipis dari tepung terigu, telur, air, dan garam.', 'Isi kulit dengan ayam suwir, gulung rapi, celup putih telur lalu goreng keemasan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Tinggi Protein', 'Favorit'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Sosis Solo Gurih')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '250 gr'),
  ('telur', '2 butir'),
  ('tepung terigu', '150 gr'),
  ('bawang putih', '3 siung'),
  ('ketumbar', '1/2 sdt'),
  ('santan', '100 ml'),
  ('garam', '1 sdt'),
  ('air', '250 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 36. Arancini Keju Renyah
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Arancini Keju Renyah', 'Bola-bola nasi isi keju leleh berbalut tepung panir renyah untuk olah nasi sisa.',
    'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=600&q=80',
    25, 4,
    array['Campur nasi hangat dengan bawang putih halus, merica, garam, dan sedikit telur.', 'Ambil sesendok adonan, pipihkan lalu isi potongan keju di tengah.', 'Bulatkan rapat, celup kocokan telur lalu gulingkan ke tepung panir.', 'Goreng hingga kuning keemasan dan renyah.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Olahan Nasi', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Arancini Keju Renyah')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '2 piring'),
  ('telur', '2 butir'),
  ('keju', '80 gr'),
  ('tepung panir', '100 gr'),
  ('bawang putih', '2 siung'),
  ('garam', '1/2 sdt'),
  ('merica', '1/4 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 37. Pie Susu Lembut
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Pie Susu Lembut', 'Kulit pie renyah dengan isian vla susu manis harum vanila.',
    'https://images.unsplash.com/photo-1519915028121-7d3463d20b13?auto=format&fit=crop&w=600&q=80',
    35, 8,
    array['Aduk tepung terigu, margarin, dan sedikit air hingga kalis lalu cetak di teflon.', 'Campur susu kental manis, kuning telur, air, dan maizena lalu saring.', 'Tuang isian ke atas kulit pie.', 'Masak dengan api sangat kecil tertutup selama 20 menit hingga set.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Favorit'],
    array['breakfast']
  where not exists (select 1 from public.recipes where title = 'Pie Susu Lembut')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tepung terigu', '150 gr'),
  ('margarin', '80 gr'),
  ('telur', '2 butir'),
  ('susu kental manis', '100 ml'),
  ('tepung maizena', '1 sdm'),
  ('air', '100 ml')
) as v(name, qty);

-- 38. Susu Kedelai Hangat
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Susu Kedelai Hangat', 'Minuman nabati tinggi protein beraroma daun pandan segar.',
    'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=600&q=80',
    25, 3,
    array['Rendam kacang kedelai semalaman lalu buang kulit arinya.', 'Blender kedelai dengan air matang hingga halus.', 'Saring menggunakan kain bersih untuk memisahkan ampas.', 'Rebus sari kedelai dengan daun pandan, sedikit garam, dan gula hingga matang.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Makanan Diet', 'Tinggi Protein', 'Rendah Kalori'],
    array['breakfast']
  where not exists (select 1 from public.recipes where title = 'Susu Kedelai Hangat')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kacang kedelai', '150 gr'),
  ('air', '800 ml'),
  ('daun pandan', '2 lembar'),
  ('gula', '2 sdm'),
  ('garam', '1/4 sdt')
) as v(name, qty);

-- 39. Sup Kentang Wortel Bening
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Sup Kentang Wortel Bening', 'Sup bening hangat dengan kentang empuk, wortel manis, dan seledri.',
    'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
    20, 3,
    array['Potong dadu kentang dan iris wortel.', 'Tumis bawang putih geprek sampai harum.', 'Tuang air, masak kentang dan wortel sampai empuk.', 'Bumbui garam dan merica lalu taburi daun bawang serta seledri.'],
    'Sayur & Kuah Segar',
    array['Makanan Diet', 'Menu Kentang', 'Menu Wortel', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Sup Kentang Wortel Bening')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kentang', '2 buah'),
  ('wortel', '2 buah'),
  ('bawang putih', '3 siung'),
  ('daun bawang', '1 batang'),
  ('seledri', '1 batang'),
  ('merica', '1/4 sdt'),
  ('garam', '1 sdt'),
  ('air', '800 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 40. Tumis Brokoli Bawang Putih
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tumis Brokoli Bawang Putih', 'Tumisan brokoli dan wortel renyah rendah kalori berbumbu saus tiram.',
    'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=600&q=80',
    12, 2,
    array['Potong brokoli per kuntum dan iris tipis wortel.', 'Tumis bawang putih cincang sampai wangi.', 'Masukkan wortel dan sedikit air, masak 2 menit.', 'Masukkan brokoli dan saus tiram, aduk cepat 2 menit agar tetap renyah.'],
    'Menu Hemat & Praktis Harian',
    array['Makanan Diet', 'Menu Wortel', 'Rendah Kalori', 'Cepat & Praktis'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tumis Brokoli Bawang Putih')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('brokoli', '1 bonggol'),
  ('wortel', '1 buah'),
  ('bawang putih', '4 siung'),
  ('saus tiram', '1 sdm'),
  ('garam', 'secukupnya'),
  ('air', '50 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 41. Bubur Ayam Rumahan
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Bubur Ayam Rumahan', 'Bubur nasi hangat gurih dengan suwiran ayam dan daun bawang.',
    'https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=600&q=80',
    30, 3,
    array['Masak nasi dengan air dan garam sambil sesekali diaduk hingga menjadi bubur lembut.', 'Rebus ayam dengan bawang putih dan sedikit garam lalu suwir.', 'Sajikan bubur di mangkuk dengan kaldu ayam hangat.', 'Tambahkan ayam suwir, kecap manis, daun bawang, dan seledri.'],
    'Olahan Nasi & Mie',
    array['Olahan Nasi', 'Tinggi Protein', 'Favorit'],
    array['breakfast', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Bubur Ayam Rumahan')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '2 piring'),
  ('ayam', '200 gr'),
  ('bawang putih', '3 siung'),
  ('daun bawang', '1 batang'),
  ('seledri', '1 batang'),
  ('kecap manis', '2 sdm'),
  ('garam', '1 sdt'),
  ('air', '1 liter')
) as v(name, qty);

-- 42. Nasi Uduk Rice Cooker
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Nasi Uduk Rice Cooker', 'Nasi gurih santan praktis dimasak langsung di rice cooker.',
    'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?auto=format&fit=crop&w=600&q=80',
    30, 4,
    array['Cuci bersih beras lalu tiriskan.', 'Masukkan santan, air, serai memar, daun salam, daun pandan, dan garam.', 'Aduk rata lalu masak di rice cooker sampai matang.', 'Aduk perlahan saat tombol warm menyala lalu sajikan hangat.'],
    'Olahan Nasi & Mie',
    array['Olahan Nasi', 'Menu Hemat Anak Kos', 'Favorit'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Nasi Uduk Rice Cooker')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '3 piring'),
  ('santan', '200 ml'),
  ('serai', '1 batang'),
  ('daun salam', '2 lembar'),
  ('daun pandan', '1 lembar'),
  ('garam', '1 sdt'),
  ('air', '300 ml')
) as v(name, qty);

-- 43. Nasi Kuning Sederhana
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Nasi Kuning Sederhana', 'Nasi kuning harum kunyit dan serai untuk sarapan spesial.',
    'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=600&q=80',
    35, 4,
    array['Haluskan kunyit dan bawang putih lalu saring airnya.', 'Campur air kunyit, santan, serai, daun salam, dan garam bersama nasi/beras.', 'Kukus atau masak hingga matang dan pulen.', 'Sajikan bersama irisan telur dadar dan timun.'],
    'Olahan Nasi & Mie',
    array['Olahan Nasi', 'Favorit'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Nasi Kuning Sederhana')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '3 piring'),
  ('kunyit', '3 cm'),
  ('bawang putih', '2 siung'),
  ('santan', '200 ml'),
  ('serai', '1 batang'),
  ('daun salam', '2 lembar'),
  ('garam', '1 sdt'),
  ('telur', '2 butir')
) as v(name, qty);

-- 44. Nasi Liwet Teri
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Nasi Liwet Teri', 'Nasi gurih wangi bawang merah dan serai dengan taburan cabai rawit.',
    'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=600&q=80',
    35, 4,
    array['Tumis irisan bawang merah, bawang putih, dan cabai rawit hingga harum.', 'Masukkan serai dan daun salam, aduk sebentar.', 'Campurkan ke nasi atau beras bersama air dan garam.', 'Masak hingga matang meresap lalu sajikan hangat.'],
    'Olahan Nasi & Mie',
    array['Olahan Nasi', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Nasi Liwet Teri')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('nasi', '3 piring'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('cabai rawit', '5 buah'),
  ('serai', '2 batang'),
  ('daun salam', '2 lembar'),
  ('garam', '1 sdt'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 45. Ayam Teriyaki Rumahan
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ayam Teriyaki Rumahan', 'Ayam fillet tumis saus manis gurih dengan bawang bombay.',
    'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
    20, 3,
    array['Potong dadu ayam fillet lalu marinasi dengan bawang putih, saus tiram, kecap manis, dan merica 10 menit.', 'Tumis ayam hingga berubah warna dan matang.', 'Masukkan irisan bawang bombay dan sedikit air.', 'Masak hingga kuah mengental lalu sajikan bersama nasi hangat.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Cepat & Praktis', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ayam Teriyaki Rumahan')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '300 gr'),
  ('bawang bombay', '1 buah'),
  ('bawang putih', '3 siung'),
  ('saus tiram', '2 sdm'),
  ('kecap manis', '2 sdm'),
  ('merica', '1/2 sdt'),
  ('air', '100 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 46. Ayam Geprek Sambal Bawang
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Ayam Geprek Sambal Bawang', 'Ayam goreng renyah digeprek dengan sambal bawang super pedas.',
    'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80',
    30, 2,
    array['Bumbui ayam dengan bawang putih halus dan garam.', 'Balur ayam ke adonan tepung terigu dan air lalu goreng hingga renyah.', 'Ulek kasar cabai rawit, bawang putih, dan garam lalu siram sedikit minyak panas.', 'Geprek ayam goreng di atas sambal lalu sajikan dengan timun dan nasi.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Menu Hemat Anak Kos', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Ayam Geprek Sambal Bawang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '2 potong'),
  ('tepung terigu', '100 gr'),
  ('cabai rawit', '10 buah'),
  ('bawang putih', '4 siung'),
  ('timun', '1 buah'),
  ('garam', '1 sdt'),
  ('air', '100 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 47. Rolade Tahu Wortel
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Rolade Tahu Wortel', 'Olahan tahu kukus isi wortel dan daun bawang yang lembut dan tinggi protein.',
    'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
    35, 4,
    array['Hancurkan tahu lalu peras sedikit airnya.', 'Campur tahu dengan wortel parut, daun bawang, telur, bawang putih halus, garam, dan merica.', 'Dadar tipis satu butir telur sebagai kulit, ratakan adonan tahu lalu gulung.', 'Kukus 20 menit, potong-potong dan sajikan atau goreng sebentar.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Makanan Diet', 'Menu Wortel', 'Tinggi Protein', 'Rendah Kalori'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Rolade Tahu Wortel')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '6 potong'),
  ('wortel', '1 buah'),
  ('telur', '2 butir'),
  ('daun bawang', '1 batang'),
  ('bawang putih', '3 siung'),
  ('merica', '1/2 sdt'),
  ('garam', '1 sdt')
) as v(name, qty);

-- 48. Bola-Bola Tahu Crispy
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Bola-Bola Tahu Crispy', 'Camilan bola tahu lembut di dalam dan garing di luar.',
    'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=600&q=80',
    20, 4,
    array['Hancurkan tahu putih dan peras airnya.', 'Campur tahu dengan tepung terigu, telur, daun bawang, bawang putih halus, garam, dan merica.', 'Bentuk bulat kecil sebesar bakso.', 'Goreng dengan api sedang sampai kuning kecokelatan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Bola-Bola Tahu Crispy')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tahu', '5 potong'),
  ('telur', '1 butir'),
  ('tepung terigu', '3 sdm'),
  ('daun bawang', '1 batang'),
  ('bawang putih', '2 siung'),
  ('merica', '1/4 sdt'),
  ('garam', '1/2 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 49. Kentang Mustofa Renyah
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Kentang Mustofa Renyah', 'Kering kentang balado manis pedas yang tahan lama untuk stok lauk.',
    'https://images.unsplash.com/photo-1518013431117-eb1465fa5752?auto=format&fit=crop&w=600&q=80',
    40, 5,
    array['Iris kentang bentuk korek api, cuci sampai air bening lalu tiriskan.', 'Goreng kentang sampai kering renyah.', 'Tumis cabai merah dan bawang putih halus dengan gula merah, asam jawa, dan garam sampai berkaramel.', 'Matikan api, masukkan kentang goreng dan aduk cepat hingga rata.'],
    'Menu Utama Harian',
    array['Menu Kentang', 'Snack', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Kentang Mustofa Renyah')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kentang', '500 gr'),
  ('cabai merah', '6 buah'),
  ('bawang putih', '3 siung'),
  ('gula merah', '2 sdm'),
  ('asam jawa', '1 sdm'),
  ('garam', '1 sdt'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

-- 50. Tumis Tauge Tahu
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Tumis Tauge Tahu', 'Tumisan hemat dan super cepat kaya protein nabati.',
    'https://images.unsplash.com/photo-1543339308-43e59d6b73a6?auto=format&fit=crop&w=600&q=80',
    12, 2,
    array['Potong dadu tahu lalu goreng setengah matang.', 'Tumis bawang merah, bawang putih, dan cabai merah hingga harum.', 'Masukkan tahu, tauge, saus tiram, dan sedikit air.', 'Aduk cepat 1-2 menit, tambahkan daun bawang lalu angkat.'],
    'Menu Hemat & Praktis Harian',
    array['Makanan Diet', 'Tinggi Protein', 'Rendah Kalori', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Tumis Tauge Tahu')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tauge', '150 gr'),
  ('tahu', '4 potong'),
  ('bawang merah', '3 siung'),
  ('bawang putih', '2 siung'),
  ('cabai merah', '2 buah'),
  ('daun bawang', '1 batang'),
  ('saus tiram', '1 sdm'),
  ('garam', 'secukupnya'),
  ('air', '50 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 51. Udang Saus Tiram
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Udang Saus Tiram', 'Udang segar tumis saus tiram gurih dengan irisan bawang bombay.',
    'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=600&q=80',
    18, 3,
    array['Bersihkan udang lalu lumuri sedikit jeruk nipis.', 'Tumis bawang putih dan bawang bombay hingga harum.', 'Masukkan udang sampai berubah warna merah muda.', 'Tuang saus tiram, saus tomat, merica, garam, dan sedikit air, masak hingga mengental.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Cepat & Praktis', 'Favorit'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Udang Saus Tiram')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('udang', '300 gr'),
  ('bawang bombay', '1 buah'),
  ('bawang putih', '3 siung'),
  ('saus tiram', '2 sdm'),
  ('saus tomat', '1 sdm'),
  ('jeruk nipis', '1 buah'),
  ('merica', '1/4 sdt'),
  ('air', '80 ml'),
  ('minyak goreng', '1 sdm')
) as v(name, qty);

-- 52. Cumi Tumis Cabai Hijau
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Cumi Tumis Cabai Hijau', 'Cumi empuk ditumis cepat bersama bawang dan tomat.',
    'https://images.unsplash.com/photo-1551218808-94e220e084d2?auto=format&fit=crop&w=600&q=80',
    18, 3,
    array['Bersihkan cumi lalu potong cincin dan beri perasan jeruk nipis.', 'Tumis bawang merah, bawang putih, cabai rawit, dan tomat.', 'Masukkan cumi, garam, dan gula.', 'Masak cepat 3-4 menit agar cumi tidak alot.'],
    'Menu Utama Harian',
    array['Tinggi Protein', 'Cepat & Praktis'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Cumi Tumis Cabai Hijau')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('cumi', '300 gr'),
  ('bawang merah', '5 siung'),
  ('bawang putih', '3 siung'),
  ('cabai rawit', '6 buah'),
  ('tomat', '1 buah'),
  ('jeruk nipis', '1 buah'),
  ('garam', '1/2 sdt'),
  ('gula', '1/2 sdt'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 53. Salad Ayam Panggang
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Salad Ayam Panggang', 'Salad segar rendah kalori dengan dada ayam panggang, tomat, timun, dan wortel.',
    'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
    18, 2,
    array['Bumbui dada ayam dengan bawang putih halus, garam, dan merica.', 'Panggang ayam di wajan anti lengket hingga matang kecokelatan lalu iris.', 'Tata kol, wortel parut, timun, dan tomat di mangkuk.', 'Letakkan irisan ayam di atasnya dan beri perasan jeruk nipis.'],
    'Menu Hemat & Praktis Harian',
    array['Makanan Diet', 'Menu Wortel', 'Tinggi Protein', 'Rendah Kalori', 'Cepat & Praktis', 'Favorit'],
    array['breakfast', 'lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Salad Ayam Panggang')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('ayam', '200 gr'),
  ('tomat', '2 buah'),
  ('timun', '1 buah'),
  ('wortel', '1 buah'),
  ('kol', '100 gr'),
  ('bawang putih', '2 siung'),
  ('jeruk nipis', '1 buah'),
  ('merica', '1/4 sdt'),
  ('garam', 'secukupnya')
) as v(name, qty);

-- 54. Orek Tempe Basah Pedas
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Orek Tempe Basah Pedas', 'Tempe potong dadu masak kecap pedas manis yang cocok untuk makan malam cepat.',
    'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=600&q=80',
    15, 3,
    array['Potong dadu tempe lalu goreng sebentar agar tidak hancur.', 'Tumis bawang merah, bawang putih, dan cabai rawit sampai harum.', 'Tambahkan kecap manis, saus tiram, air, dan garam.', 'Masukkan tempe, masak sampai bumbu meresap dan sedikit menyusut.'],
    'Tanpa Daging Tapi Ada Protein!',
    array['Tinggi Protein', 'Cepat & Praktis', 'Menu Hemat Anak Kos'],
    array['lunch', 'dinner']
  where not exists (select 1 from public.recipes where title = 'Orek Tempe Basah Pedas')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('tempe', '1 papan'),
  ('bawang merah', '4 siung'),
  ('bawang putih', '2 siung'),
  ('cabai rawit', '5 buah'),
  ('kecap manis', '3 sdm'),
  ('saus tiram', '1 sdm'),
  ('garam', 'secukupnya'),
  ('air', '100 ml'),
  ('minyak goreng', '2 sdm')
) as v(name, qty);

-- 55. Risoles Sayur Mayo
with r as (
  insert into public.recipes (title, description, image_url, cook_time, servings, steps, category, tags, suitable_meal_types)
  select 'Risoles Sayur Mayo', 'Risoles lembut isi kentang, wortel, dan telur dengan balutan panir renyah.',
    'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=600&q=80',
    40, 6,
    array['Potong dadu kecil kentang dan wortel lalu tumis dengan bawang putih, garam, merica, dan sedikit air hingga empuk.', 'Buat kulit tipis dari tepung terigu, telur, susu, dan air.', 'Isi kulit dengan tumisan sayur dan potongan telur rebus, lipat rapi.', 'Celup kocokan telur, gulingkan di tepung panir lalu goreng sampai keemasan.'],
    'Cobain Bikin Snack Ini!',
    array['Snack', 'Menu Kentang', 'Menu Wortel', 'Favorit'],
    array['breakfast', 'lunch']
  where not exists (select 1 from public.recipes where title = 'Risoles Sayur Mayo')
  returning id
)
insert into public.recipe_ingredients (recipe_id, name, quantity_text)
select r.id, v.name, v.qty from r, (values
  ('kentang', '2 buah'),
  ('wortel', '2 buah'),
  ('telur', '3 butir'),
  ('tepung terigu', '150 gr'),
  ('tepung panir', '100 gr'),
  ('susu', '200 ml'),
  ('bawang putih', '3 siung'),
  ('merica', '1/2 sdt'),
  ('garam', '1 sdt'),
  ('air', '150 ml'),
  ('minyak goreng', 'secukupnya')
) as v(name, qty);

commit;
