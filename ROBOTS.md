# ROBOTS.md — Guia de Contexto e Diretrizes para Agentes de IA

Este documento serve como ponto de entrada (*harness init*) para agentes autônomos e assistentes de código (**OpenCode**, **OpenBot**, **Claude**, **Antigravity** e similares) que operem neste repositório ou dentro da VM provisionada.

---

## 1. Propósito do Projeto

Provisionar de forma **local, declarativa e reproduzível** uma máquina virtual **Ubuntu 24.04 LTS** usada como sandbox de desenvolvimento seguro para executar agentes de código (OpenCode CLI / OpenBot) sem expor o sistema operacional principal (host) do usuário.

* **Stack da VM:** Ubuntu 24.04 LTS, XFCE + xRDP, Docker Engine + Compose, Node.js 22 LTS, VS Code, OpenCode CLI e `zram-tools`.
* **Fora de escopo:** modelos de IA rodando localmente (Ollama, vLLM, llama.cpp). Toda inferência de LLM ocorre na nuvem via APIs configuradas em tempo de execução.

---

## 2. Mapa de Arquivos

* `user-data.yaml`: definição principal do Cloud-init (`#cloud-config`). Toda instalação de pacote ou configuração de sistema deve viver aqui.
* `meta-data.yaml`: metadados mínimos exigidos pelo datasource `NoCloud`.
* `gerar-seed.sh`: valida o `user-data.yaml` e empacota a `seed.iso`.
* `iniciar-vm.sh`: orquestra a criação da VM via Multipass com parâmetros de CPU, RAM e disco.
* `docs/index.html` e `README.md`: documentação para humanos. Devem permanecer sincronizados sempre que pacotes, portas ou comandos mudarem.

---

## 3. Regras de Ouro para Agentes

### Segurança e Segredos
1. **NUNCA** insira tokens, chaves de API (`OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, etc.), senhas pessoais ou chaves privadas SSH em nenhum arquivo do repositório.
2. Mantenha placeholders explícitos em `user-data.yaml` para chaves públicas SSH.
3. Não habilite compartilhamento automático de diretórios sensíveis do host (como `~/.ssh`, `~/.aws` ou `/home`) na VM.

### Idempotência e Confiabilidade
1. Scripts Bash devem sempre usar `set -euo pipefail`.
2. Antes de alterar `user-data.yaml`, preserve a sintaxe válida de `#cloud-config` (YAML estrito, indentação de 2 espaços).
3. Qualquer comando adicionado em `runcmd` deve ser seguro para execução não-interativa (use `-y` no `apt-get`, evite prompts interativos).

### Consumo de Recursos (Máquina Modesta)
1. O ambiente foi desenhado para rodar confortavelmente entre **4 GB e 8 GB de RAM na VM**.
2. Evite adicionar serviços pesados em segundo plano (como bancos de dados rodando no sistema base — prefira containers Docker sob demanda).
3. Preserve o desktop leve (**XFCE**) e a configuração de **zram**; não substitua pelo GNOME completo sem pedido explícito.

---

## 4. Checklist de Validação antes de Concluir Alterações

- [ ] `bash -n gerar-seed.sh && bash -n iniciar-vm.sh` sem erros de sintaxe.
- [ ] `cloud-init schema --config-file user-data.yaml` válido (quando `cloud-init` estiver disponível).
- [ ] Nenhum segredo ou chave real presente no diff.
- [ ] `README.md` e `docs/index.html` atualizados caso comandos ou ferramentas tenham mudado.
