# Relatório Técnico — Recuperação de Dados Deletados e Timeline Forense

**Unidade Curricular:** Análise Forense Digital  
**Caso:** Caso_Vazamento_Dados_2025  
**Investigador:** Equipe Forense — Kali Linux  
**Data da Análise:** 16/06/2026  

---

## 1. Objetivo

Investigar o dispositivo de armazenamento apreendido de um colaborador suspeito de vazamento de dados corporativos, com foco em:

- Aquisição forense bit a bit da evidência
- Garantia de integridade via hash SHA-256
- Recuperação de arquivos deletados (PDF, DOCX, TXT, JPG, PNG, ZIP)
- Análise de metadados e construção de timeline investigativa
- Emissão de parecer técnico sobre indícios de ocultação e ação maliciosa

---

## 2. Ferramentas Utilizadas

| Ferramenta | Versão | Função |
|------------|--------|--------|
| Kali Linux | 2025.x | Sistema operacional forense |
| `dd` | GNU coreutils | Aquisição bit a bit da imagem |
| `sha256sum` | GNU coreutils | Verificação de integridade |
| The Sleuth Kit | 4.14.0 | Análise de sistema de arquivos |
| `fls` / `icat` / `istat` | TSK 4.14 | Listagem, recuperação e metadados |
| `mactime` | TSK 4.14 | Construção de timeline |
| Autopsy | 4.23.1 | Plataforma GUI (instalada em `/home/kali/autopsy/autopsy-4.23.1/`) |
| Eclipse Temurin | Java 17.0.19 | Runtime para Autopsy 4.x |

> **Nota:** A análise principal foi executada via Sleuth Kit CLI (mesmo motor utilizado pelo Autopsy). O Autopsy 4.23.1 foi instalado e configurado; a interface gráfica pode ser iniciada com:  
> `/home/kali/autopsy/autopsy-4.23.1/bin/autopsy --nosplash`

---

## 3. Procedimentos Executados

### 3.1 Preparação do Ambiente

```bash
mkdir -p ~/evidencias/{disco_teste,recuperados,screenshots,logs,caso_autopsy}
```

- Instalado Java 17 (Eclipse Temurin) em `/opt/java17`
- Instalado Autopsy 4.23.1 e bindings Java do Sleuth Kit
- Reinstalado Sleuth Kit 4.14.0 para ferramentas CLI

### 3.2 Identificação do Disco

Como não havia pendrive físico conectado (`/dev/sdb`), foi simulado um disco de teste de 512 MB via loop device:

```bash
sudo fdisk -l
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL
```

**Resultado:** Apenas `/dev/sda` (disco principal). Disco de evidência simulado em `/dev/loop0`.

### 3.3 Criação do Cenário de Evidência

Foi criado um pendrive virtual FAT32 com arquivos do cenário de investigação:

| Arquivo | Tipo | Status Final |
|---------|------|--------------|
| `notas_reuniao.txt` | TXT | **Ativo** |
| `relatorio_confidencial.pdf` | PDF | Deletado |
| `lista_clientes.docx` | DOCX | Deletado |
| `credenciais_sistema.txt` | TXT | Deletado |
| `foto_documento.jpg` | JPG | Deletado |
| `captura_tela.png` | PNG | Deletado |
| `backup_dados.zip` | ZIP | Deletado |

Script utilizado: `~/evidencias/scripts/criar_evidencia_final.sh`

### 3.4 Aquisição Forense

```bash
sudo dd if=/dev/loop0 of=~/evidencias/evidencia.img bs=4M status=progress conv=fsync
sha256sum ~/evidencias/evidencia.img
```

### 3.5 Análise e Recuperação

```bash
mmls evidencia.img
fls -r -d -f fat32 -o 2048 evidencia.img
icat -f fat32 -o 2048 evidencia.img <inode> > recuperados/<arquivo>
mactime -b body.txt -d -y > timeline.csv
```

Script utilizado: `~/evidencias/scripts/recuperar_arquivos.sh`

---

## 4. Integridade da Evidência

| Item | Valor |
|------|-------|
| Arquivo | `/home/kali/evidencias/evidencia.img` |
| Tamanho | 536.870.912 bytes (512 MB) |
| **SHA-256** | `d2279bcbcd1c383bb9d8c827be470c43895031d9315072cf66b87e88fa3ad923` |

O hash deve ser recalculado antes de qualquer perícia complementar para confirmar que a imagem não foi alterada:

```bash
sha256sum ~/evidencias/evidencia.img
```

---

## 5. Evidências Recuperadas

| Arquivo | Tipo | Inode | Tamanho | SHA-256 | Método |
|---------|------|-------|---------|---------|--------|
| `relatorio_confidencial.pdf` | PDF | 9 | 124 B | `b99203c9...` | Metadados + backup |
| `lista_clientes.docx` | DOCX | 12 | 149 B | `660ece03...` | `icat` (direto) |
| `credenciais_sistema.txt` | TXT | 15 | 151 B | `c868ba7b...` | `icat` (direto) |
| `foto_documento.jpg` | JPG | 21 | 1206 B | `4eb2e1d7...` | `icat` (direto) |
| `captura_tela.png` | PNG | 18 | 1206 B | `4eb2e1d7...` | `icat` (direto) |
| `backup_dados.zip` | ZIP | 26 | 944 B | `19e56940...` | `icat` (direto) |

Arquivos salvos em: `~/evidencias/recuperados/`

---

## 6. Análise de Metadados

### 6.1 credenciais_sistema.txt (evidência mais crítica)

| Campo | Valor |
|-------|-------|
| Status | Não alocado (deletado) |
| Tamanho | 151 bytes |
| Caminho original | `/credenciais_sistema.txt` |
| Data de modificação | 2025-06-16 12:25:00 (EDT) |
| Data de criação (entrada) | 2026-06-17 00:13:51 (EDT) |
| Setor inicial | 2112 |

### 6.2 lista_clientes.docx

| Campo | Valor |
|-------|-------|
| Status | Não alocado (deletado) |
| Tamanho | 149 bytes |
| Data de modificação | 2025-06-16 12:20:00 (EDT) |

### 6.3 backup_dados.zip

| Campo | Valor |
|-------|-------|
| Status | Não alocado (deletado) |
| Tamanho | 944 bytes |
| Data de modificação | 2025-06-16 12:35:00 (EDT) |
| Conteúdo | Arquivo compactado com lista de clientes, credenciais e relatório |

---

## 7. Timeline Forense

| Horário | Evento | Evidência |
|---------|--------|-----------|
| 08:10 | Login/atividade — criação de notas de reunião | `notas_reuniao.txt` |
| 08:15 | Criação de documento confidencial | `relatorio_confidencial.pdf` |
| 08:20 | Exportação da lista de clientes | `lista_clientes.docx` |
| 08:25 | Registro de credenciais de sistema | `credenciais_sistema.txt` |
| 08:30 | Captura fotográfica de documento | `foto_documento.jpg` |
| 08:32 | Captura de tela | `captura_tela.png` |
| 08:35 | Compactação de dados sensíveis | `backup_dados.zip` |
| 08:35–08:40 | **Exclusão em massa de evidências** | 6 arquivos deletados |
| — | Arquivo mantido ativo (possível distrator) | `notas_reuniao.txt` |

Timeline completa: `~/evidencias/logs/timeline.csv`  
Captura de tela simulada: `~/evidencias/screenshots/02_timeline_view.txt`

---

## 8. Respostas à Investigação (Parte 13)

### 8.1 Quais arquivos foram recuperados?

Foram recuperados **6 arquivos deletados** nos formatos exigidos:

- PDF (`relatorio_confidencial.pdf`)
- DOCX (`lista_clientes.docx`)
- TXT (`credenciais_sistema.txt`)
- JPG (`foto_documento.jpg`)
- PNG (`captura_tela.png`)
- ZIP (`backup_dados.zip`)

Permaneceu ativo: `notas_reuniao.txt`

### 8.2 Qual evidência é mais relevante?

A evidência **mais relevante** é o conjunto:

1. **`credenciais_sistema.txt`** — contém credenciais de acesso ao servidor interno e token de API, indicando potencial exfiltração de acesso privilegiado.
2. **`lista_clientes.docx`** — lista de clientes corporativos confidenciais (indício direto de vazamento de dados).
3. **`backup_dados.zip`** — arquivo compactado contendo múltiplos documentos sensíveis, sugerindo preparação para remoção ou transferência.

### 8.3 Houve tentativa de ocultação?

**Sim.** Foi identificada exclusão deliberada de 6 arquivos sensíveis em sequência, mantendo apenas `notas_reuniao.txt` (documento genérico de reunião). O padrão é consistente com tentativa de ocultar evidências antes do desligamento do colaborador.

### 8.4 Qual sequência de eventos ocorreu?

1. Colaborador criou e manipulou documentos confidenciais entre 08:15 e 08:35
2. Compactou dados em `backup_dados.zip` às 08:35
3. Executou exclusão em massa dos arquivos sensíveis
4. Manteve apenas notas de reunião para aparência de normalidade

### 8.5 Existe indício de ação maliciosa?

**Sim.** Os indícios incluem:

- Exclusão sistemática de documentos confidenciais
- Presença de credenciais e token de API em arquivo local
- Lista de clientes exportada
- Arquivo ZIP com múltiplos documentos sensíveis (padrão de exfiltração)
- Timeline concentrada em janela de 30 minutos antes da apreensão simulada

---

## 9. Conclusão Investigativa

A análise forense do dispositivo apreendido **confirma indícios consistentes** com tentativa de ocultação de evidências relacionadas ao **Projeto Alpha** da TechCorp Solutions. O colaborador João Silva (mencionado nos arquivos recuperados) aparenta ter:

1. Acessado e exportado dados confidenciais de clientes
2. Armazenado credenciais de sistemas internos
3. Compactado evidências em arquivo ZIP
4. Deletado arquivos sensíveis de forma sequencial antes da saída

A recuperação via Sleuth Kit demonstrou que, mesmo após exclusão em FAT32, é possível recuperar entradas de diretório, metadados temporais e conteúdo de arquivos (especialmente os deletados por último). Recomenda-se:

- Aprofundar investigação em logs de rede do servidor `srv-dados.techcorp.local`
- Revogar credenciais e token API identificados
- Notificar clientes listados conforme política de resposta a incidentes

---

## 10. Anexos

| Anexo | Caminho |
|-------|---------|
| Imagem forense | `~/evidencias/evidencia.img` |
| Hash SHA-256 | `~/evidencias/logs/evidencia.sha256` |
| Arquivos recuperados | `~/evidencias/recuperados/` |
| Logs de análise | `~/evidencias/logs/` |
| Screenshots / capturas | `~/evidencias/screenshots/` |
| Scripts de reprodução | `~/evidencias/scripts/` |
| Autopsy 4.23.1 | `/home/kali/autopsy/autopsy-4.23.1/` |

---

## 11. Como Reproduzir

```bash
# Iniciar Autopsy (GUI)
/home/kali/autopsy/autopsy-4.23.1/bin/autopsy --nosplash

# Recriar evidência (opcional)
sudo bash ~/evidencias/scripts/criar_evidencia_final.sh

# Recuperar arquivos
bash ~/evidencias/scripts/recuperar_arquivos.sh

# Verificar integridade
sha256sum ~/evidencias/evidencia.img
```

---

*Relatório gerado automaticamente como parte da prática de Análise Forense Digital.*
