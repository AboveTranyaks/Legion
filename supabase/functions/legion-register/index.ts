import { createClient } from 'npm:@supabase/supabase-js@2'

const url = Deno.env.get('SUPABASE_URL')!
const secret = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ||
  JSON.parse(Deno.env.get('SUPABASE_SECRET_KEYS') || '{}').default
const admin = createClient(url, secret, { auth: { autoRefreshToken: false, persistSession: false } })
const loginPattern = /^[\p{L}\p{N}_]{3,20}$/u
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'apikey, authorization, content-type, x-client-info',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Content-Type': 'application/json',
}

function respond(status: number, message: string) {
  return new Response(JSON.stringify({ message }), { status, headers: cors })
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors })
  if (req.method !== 'POST') return respond(405, 'Метод не поддерживается.')
  if (Number(req.headers.get('content-length') || 0) > 1024) return respond(413, 'Слишком большой запрос.')

  let body: Record<string, unknown>
  try { body = await req.json() } catch { return respond(400, 'Проверьте данные регистрации.') }
  const login = typeof body.login === 'string' ? body.login.trim().normalize('NFKC').toLowerCase() : ''
  const password = typeof body.password === 'string' ? body.password : ''
  if (!loginPattern.test(login)) return respond(400, 'Логин: 3–20 букв, цифр или символов _.')
  if (password.length < 8 || password.length > 72) return respond(400, 'Пароль: от 8 до 72 символов.')

  const ip = req.headers.get('x-forwarded-for')?.split(',')[0]?.trim() ||
    req.headers.get('cf-connecting-ip') || 'unknown'
  const ipDigest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(ip))
  const ipHash = Array.from(new Uint8Array(ipDigest), b => b.toString(16).padStart(2, '0')).join('')
  const { data: allowed, error: limitError } = await admin.rpc('legion_allow_registration', { p_client_hash: ipHash })
  if (limitError) return respond(503, 'Регистрация временно недоступна.')
  if (!allowed) return respond(429, 'Слишком много попыток регистрации. Повторите через час.')

  const bytes = new TextEncoder().encode('legion-login:' + login)
  const digest = await crypto.subtle.digest('SHA-256', bytes)
  const hex = Array.from(new Uint8Array(digest), b => b.toString(16).padStart(2, '0')).join('')
  const email = hex + '@accounts.abovetranyaks.github.io'
  const { error } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { legion_login: login },
  })
  if (error) return respond(error.status === 422 ? 409 : 500,
    error.status === 422 ? 'Этот логин уже занят.' : 'Не удалось создать аккаунт.')
  return new Response(JSON.stringify({ ok: true }), { status: 201, headers: cors })
})
