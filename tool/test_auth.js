const url = "https://xjdninjkieutaqjswfdw.supabase.co/auth/v1/token?grant_type=password";
const key = "sb_publishable_WUUSQ4GDec2H9B63c21-1g_57OcWFT1";

async function testLogin(email, password) {
  const res = await fetch(url, {
    method: "POST",
    headers: {
      "apikey": key,
      "Content-Type": "application/json"
    },
    body: JSON.stringify({ email, password })
  });
  const data = await res.json();
  console.log(email, res.status, data.access_token ? "ACCESS_TOKEN_OK" : data);
}

(async () => {
  await testLogin("buyer@lokara.test", "LokaraBuyer123!");
  await testLogin("seller@lokara.test", "LokaraSeller123!");
  await testLogin("admin@lokara.test", "LokaraAdmin123!");
})();
