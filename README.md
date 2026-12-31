# Persona OpenClaw 💎🍀

Kumpulan persona OpenClaw yang bisa dipilih sebelum di-patch. Satu perintah, pilih karakter, langsung terpasang (file lama otomatis di-backup).

## Karakter tersedia

| Nama | Karakter | File |
|---|---|---|
| `ruche` | Ruche Luvis — Jester dari Rondalum 🍀🃏 | `SOUL.md`, `IDENTITY.md` |
| `charlotta` | Carlotta Montelli (Charlotta) — Putri kedua Montelli, Opal, kekasih Alfa 💎 | `SOUL.md`, `IDENTITY.md`, `AGENTS.md`, `USER.md`, `CHARLOTTA.md` |

## One-line patch (pilih karakter dulu)

```bash
curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash
```

Saat dijalankan di terminal interaktif, muncul menu pilih karakter sebelum patch. Bila non-interaktif, default `ruche`.

## One-line patch langsung ke karakter tertentu

```bash
# Carlotta Montelli (Charlotta)
curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash -s -- charlotta

# Ruche Luvis
curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash -s -- ruche
```

Atau lewat clone:

```bash
git clone https://github.com/alfamanz/persona-openclaw.git
cd persona-openclaw && ./install.sh          # menu pilih karakter
cd persona-openclaw && ./install.sh charlotta
./install.sh --list                          # lihat daftar karakter
```

## Opsi

- `OPENCLAW_WORKSPACE=/path/ke/workspace` — paksa target workspace (default: `agents.<OPENCLAW_AGENT>.workspace` di `openclaw.json`, lalu `~/.openclaw/workspace`)
- `OPENCLAW_AGENT=admin` — agen yang identity-nya ikut di-patch (default `admin`)
- `OPENCLAW_PATCH_IDENTITY=0` — jangan ubah `identity` di `openclaw.json`
- `PERSONA_CHAR=charlotta` — pilih karakter lewat env var
- `PERSONA_REPO` / `PERSONA_REF` — override sumber repo/branch

## Cara kerja

- Mengambil berkas dari `characters/<karakter>/` (manifest: `manifest.txt`)
- Menyalin `*.md` ke workspace target; file yang berbeda otomatis di-backup sebagai `*.bak-YYYYMMDD-HHMMSS`
- Bila `openclaw` tersedia, `identity` agen (`name`, `theme`, `emoji`) ikut di-patch lewat `openclaw config patch --stdin`
- Idempoten: menjalankan ulang untuk karakter yang sama tidak membuat backup baru
