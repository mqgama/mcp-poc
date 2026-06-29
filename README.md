# Agenda MCP

A personal contact book exposed as an **MCP (Model Context Protocol) server**, built with Ruby on Rails 8. Log in with GitHub, manage your contacts through the web UI, and let AI assistants like Claude interact with your contact list programmatically.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com)

---

## What it does

Agenda MCP bridges a traditional contact management web app with the Model Context Protocol. After signing in with GitHub, you receive an API key that MCP clients can use to read and write your contacts. The app also enriches Brazilian addresses automatically via the [ViaCEP](https://viacep.com.br) API.

---

## Features

### Web UI
- GitHub OAuth login
- Create, edit, and delete contacts
- Address enrichment from Brazilian ZIP codes (CEP)
- Personal API key management (`/me`)
- MCP client configuration snippets (ready to copy)

### MCP Tools (8 tools exposed)

| Tool | Description |
|---|---|
| `list_contacts` | List all contacts with full details |
| `get_contact` | Fetch a single contact by ID |
| `create_contact` | Create a contact (optional CEP auto-fill) |
| `update_contact` | Update contact fields |
| `delete_contact` | Remove a contact |
| `search_contacts` | Search by name, phone, city, or neighborhood |
| `lookup_cep` | Look up a Brazilian address by ZIP code |
| `enrich_contact_address` | Fill address fields from a contact's existing CEP |

---

## Tech stack

| Layer | Technology |
|---|---|
| Framework | Ruby on Rails 8.0 |
| Language | Ruby 3.4 |
| Database | PostgreSQL |
| Web server | Puma + Thruster |
| Auth | OmniAuth GitHub |
| MCP | [`mcp` gem](https://github.com/modelcontextprotocol/ruby-sdk) |
| Deploy | Docker + Railway |

---

## Quickstart (local)

**Prerequisites:** Ruby 3.4, PostgreSQL, a [GitHub OAuth App](https://github.com/settings/developers)

```bash
git clone https://github.com/mqgama/mcp-poc.git
cd mcp-poc

cp .env.example .env
# Fill in DATABASE_URL, GITHUB_CLIENT_ID, GITHUB_CLIENT_SECRET

bundle install
bin/rails db:setup
bin/rails server
```

Open [http://localhost:3000](http://localhost:3000) and sign in with GitHub.

---

## Environment variables

| Variable | Required | Description |
|---|---|---|
| `DATABASE_URL` | Yes | PostgreSQL connection string |
| `GITHUB_CLIENT_ID` | Yes | GitHub OAuth App client ID |
| `GITHUB_CLIENT_SECRET` | Yes | GitHub OAuth App client secret |
| `APP_HOST` | Production | Full public URL (e.g. `https://yourapp.up.railway.app`) — fixes OAuth callback URL behind a reverse proxy |
| `RAILS_MASTER_KEY` | Production | Contents of `config/master.key` |
| `SECRET_KEY_BASE` | Production | Generate with `bin/rails secret` |

See `.env.example` for a template.

---

## MCP configuration

After signing in, go to **`/me`** to find your API key and ready-to-paste configuration snippets.

### Claude Desktop (via mcp-remote)

```json
{
  "mcpServers": {
    "agenda": {
      "command": "npx",
      "args": [
        "mcp-remote",
        "https://yourapp.up.railway.app/mcp",
        "--header",
        "Authorization: Bearer YOUR_API_KEY"
      ]
    }
  }
}
```

### Direct HTTP (curl)

```bash
curl -X POST https://yourapp.up.railway.app/mcp \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

---

## Deploy on Railway

1. Fork this repo
2. Create a new Railway project and connect your fork
3. Add a **PostgreSQL** plugin
4. Set environment variables:
   - `RAILS_MASTER_KEY` — contents of `config/master.key`
   - `SECRET_KEY_BASE` — output of `bin/rails secret`
   - `GITHUB_CLIENT_ID` / `GITHUB_CLIENT_SECRET` — from a new GitHub OAuth App
   - `APP_HOST` — your Railway public domain
5. Deploy — `db:prepare` runs automatically before each deploy

---

## License

MIT
