# Automação de VM Ubuntu Local + OpenCode CLI (Cloud-init)

Pacote de infraestrutura como código (IaC) local para subir uma máquina virtual **Ubuntu 24.04 LTS** isolada, reproduzível e pronta para desenvolvimento com **OpenCode CLI / OpenBot**, **Docker**, **Node.js LTS**, **VS Code** e **interface gráfica leve (XFCE + xRDP)**.

> **Inferência na nuvem:** este setup **não** instala Ollama nem modelos locais. O OpenCode CLI conecta-se aos modelos via API na nuvem, mantendo o consumo de RAM e disco enxuto para máquinas pessoais modestas.

---

## Estrutura dos Arquivos

| Arquivo | Função |
| :--- | :--- |
| `docs/index.html` | Manual completo e amigável para abrir direto no navegador |
| `cloud-init/user-data.yaml` | Provisionamento automático no primeiro boot (pacotes, usuário, XFCE, Docker, Node, VS Code, OpenCode CLI, zram) |
| `cloud-init/meta-data.yaml` | Identificação da instância para o provedor `NoCloud` |
| `scripts/gerar-seed.sh` | Valida o YAML e gera a imagem `seed.iso` (para VirtualBox ou KVM/libvirt) |
| `scripts/iniciar-vm.sh` | Sobe a VM automaticamente via **Multipass** |
| `ROBOTS.md` | Diretrizes e contexto para agentes de IA (OpenCode, OpenBot, Claude, Antigravity) |

---

## Requisitos Recomendados

| Perfil | RAM no Host | RAM na VM | Disco na VM | Experiência |
| :--- | :--- | :--- | :--- | :--- |
| **Mínimo funcional** | 8 GB | 4 GB | 25 GB | XFCE + OpenCode CLI + Node + 1–2 containers leves |
| **Recomendado** | 16 GB | 6 GB a 8 GB | 30 GB+ | XFCE + VS Code + vários containers Docker + OpenBot liso |

---

## Início Rápido (via Multipass)

1. **Instale o Multipass no host (Ubuntu):**
   ```bash
   sudo snap install multipass
   ```
2. **Adicione sua chave pública SSH** no arquivo `user-data.yaml` (substitua o placeholder em `ssh_authorized_keys`).
3. **Dê permissão de execução e suba a VM:**
   ```bash
   chmod +x gerar-seed.sh iniciar-vm.sh
   ./iniciar-vm.sh opencode-dev 4 6G 30G
   ```
4. **Acesse a VM:**
   - **Terminal:** `multipass shell opencode-dev` ou `ssh dev@<IP_DA_VM>`
   - **Interface gráfica (XFCE):** abra o cliente RDP (ex: Remmina no Linux ou Área de Trabalho Remota no Windows) e conecte em `<IP_DA_VM>:3389` com o usuário `dev`.
   - **Troque a senha padrão imediatamente:** `passwd`

---

## Uso Alternativo (VirtualBox ou KVM/libvirt via `seed.iso`)

Se preferir VirtualBox ou `virt-install` (KVM):
1. Instale o utilitário de ISO: `sudo apt install cloud-image-utils`
2. Gere a ISO de provisionamento:
   ```bash
   ./gerar-seed.sh
   ```
3. Crie uma VM usando uma imagem **Ubuntu Cloud Image** (`.img` / `.ova`) e anexe `seed.iso` como disco óptico no primeiro boot.

---

## Boas Práticas de Segurança

* **Isolamento:** mantenha o OpenBot/OpenCode CLI, credenciais de teste e containers restritos à VM. Não monte a pasta `/home` inteira do seu host dentro da VM.
* **Segredos:** nunca coloque chaves de API reais dentro do `user-data.yaml`. Configure variáveis de ambiente apenas após o login na VM.
* **Snapshots:** tire um snapshot logo após o primeiro boot concluído. Se um experimento ou agente bagunçar o ambiente, restaure em segundos.
