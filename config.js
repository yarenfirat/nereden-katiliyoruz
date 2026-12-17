// config.js olarak kopyala ve kendi değerlerini yaz.
// Supabase > Project Settings > API Keys:
//   - Project URL
//   - Publishable key (sb_publishable_...) ya da eski "anon public" key
// Bu anahtar tarayıcıda görünmek üzere tasarlanmıştır; güvenliği RLS sağlar.
// service_role / secret key'i ASLA buraya koyma.
window.HARITA_CONFIG = {
  supabaseUrl: "https://knywvjzhmuqiivdsooph.supabase.co",
  supabaseKey: "sb_publishable_GOsnpvTf1C90q397tsiuJA_mydouMUF",
  defaultCohort: "DA12"
};
//tr-harita sifre db