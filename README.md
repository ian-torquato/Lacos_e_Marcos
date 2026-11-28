# Laços e Marcos

Aplicativo para acompanhar o desenvolvimento de bebês: marcos do desenvolvimento, vacinas,
crescimento, memórias (fotos e vídeos), orientações e vários cuidadores (mãe, pai, avós, babá)
acompanhando o mesmo bebê. Projeto do RAITec.

O repositório tem duas partes:

| Pasta | O que é | Tecnologia |
|---|---|---|
| `lib/`, `android/`, `ios/`, `web/`... | O **app** | Flutter (Dart) |
| `backend/` | A **API** e o **banco de dados** | Python (FastAPI) + PostgreSQL, rodando no Docker |

Este guia mostra como rodar **as duas partes na sua máquina**, do zero.
Siga na ordem. Na primeira vez leva de 30 a 60 minutos, por causa das instalações.

---

## Sumário

1. [Instalar as ferramentas](#1-instalar-as-ferramentas-uma-vez-só)
2. [Baixar o projeto](#2-baixar-o-projeto)
3. [Rodar o backend (API + banco)](#3-rodar-o-backend-api--banco)
4. [Rodar o app Flutter](#4-rodar-o-app-flutter)
5. [Ligar o app à API](#5-ligar-o-app-à-api)
6. [Dia a dia com o Git](#6-dia-a-dia-com-o-git)
7. [Problemas comuns](#7-problemas-comuns)

---

## 1. Instalar as ferramentas (uma vez só)

| Ferramenta | Para quê | Obrigatório para |
|---|---|---|
| [Git](https://git-scm.com/downloads) ou [GitHub Desktop](https://desktop.github.com/) | Baixar e enviar código | todos |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Rodar a API e o banco sem instalar Python nem PostgreSQL | quem usa o backend (todos que testam o app com dados) |
| [Flutter](https://docs.flutter.dev/get-started/install) | Rodar o app | quem mexe no app |
| [VS Code](https://code.visualstudio.com/) (+ extensões **Flutter** e **Python**) | Editar o código | recomendado |
| [Android Studio](https://developer.android.com/studio) | Emulador Android | quem quer testar no Android |

### Docker no Windows (passo a passo)

O Docker no Windows depende do **WSL** (Linux dentro do Windows).

1. Abra o **PowerShell como administrador**: menu Iniciar → digite *PowerShell* → botão direito → **Executar como administrador**.
2. Rode:
   ```powershell
   wsl --install
   ```
3. **Reinicie o computador.** É obrigatório.
4. Se abrir uma janela pedindo usuário e senha do Ubuntu, crie qualquer um. Não interfere no projeto.
5. Instale e abra o **Docker Desktop**. Espere aparecer **Engine running** no canto inferior esquerdo.
6. Teste no PowerShell:
   ```powershell
   docker run hello-world
   ```
   Se aparecer *"Hello from Docker!"*, está tudo certo.

Se der erro aqui (ex.: *"WSL is not installed"*), veja [Problemas comuns](#7-problemas-comuns).

### Docker no Linux

```bash
sudo apt install docker.io docker-compose-v2
sudo usermod -aG docker $USER     # depois saia e entre de novo na sessão
docker run hello-world
```

### Flutter

Siga o [guia oficial](https://docs.flutter.dev/get-started/install) do seu sistema e depois rode:
```bash
flutter doctor
```
Resolva o que aparecer com ❌ (pelo menos a parte do Android ou do Chrome). O projeto pede **Dart 3.13 ou superior**: confira com `flutter --version`.

---

## 2. Baixar o projeto

### Pelo GitHub Desktop

1. **File → Clone repository → URL**.
2. Cole `https://github.com/levis1227/Lacos_e_Marcos`.
3. Escolha uma pasta **fora do OneDrive** (ex.: `C:\projetos\`). Pastas sincronizadas atrapalham o Flutter.
4. Clique em **Clone**.

### Pelo terminal

```bash
git clone https://github.com/levis1227/Lacos_e_Marcos.git
cd Lacos_e_Marcos
```

> Se o backend ainda não estiver na `main` (Pull Request não aceito), troque para a branch dele:
> GitHub Desktop → **Current branch** → `feature/backend`, ou no terminal `git checkout feature/backend`.
> A pasta `backend/` precisa aparecer dentro do projeto.

### Abrir um terminal na pasta do projeto

- **VS Code:** abra a pasta do projeto e use **Terminal → New Terminal**.
- **GitHub Desktop:** **Repository → Open in Visual Studio Code**.
- **Explorador de Arquivos (Windows):** entre na pasta, clique na barra de endereço, digite `powershell` e aperte Enter.

Todos os comandos abaixo são digitados nesse terminal.

---

## 3. Rodar o backend (API + banco)

Com o **Docker Desktop aberto** (*Engine running*):

**Windows (PowerShell)**
```powershell
cd backend
copy .env.example .env
docker compose up -d --build
```

**Linux / macOS**
```bash
cd backend
cp .env.example .env
docker compose up -d --build
```

Na primeira vez o Docker baixa as imagens, o que leva alguns minutos. No fim devem aparecer `db`, `api` e `pgadmin` como **Started** ou **Healthy**.
Eles também aparecem no Docker Desktop, em **Containers → lacos-e-marcos**.

### Conferir se funcionou

| Abra no navegador | O que deve aparecer |
|---|---|
| http://localhost:8000 | `{"mensagem": "API Laços e Marcos funcionando!"}` |
| http://localhost:8000/docs | A documentação interativa (Swagger) com todas as rotas |
| http://localhost:5050 | O pgAdmin, já conectado ao banco (se pedir a senha do banco: `app`) |

### Testar as rotas pelo navegador (Swagger)

1. Em http://localhost:8000/docs, clique em **Authorize** (cadeado, no topo).
2. Em **username** coloque `maria@teste.com` e em **password** coloque `senha123`. Clique em **Authorize** e depois em **Close**.
3. Abra uma rota, por exemplo **GET /api/v1/babies**, e clique em **Try it out → Execute**.

### Usuários de exemplo

O banco já vem com dados falsos para teste (senha de todos: `senha123`):

| E-mail | Quem é | Pode |
|---|---|---|
| `maria@teste.com` | mãe do **Marcos** | tudo (admin) |
| `joao@teste.com` | pai do Marcos | registrar marcos, vacinas... (editor) |
| `lucia@teste.com` | avó do Marcos | só visualizar (viewer) |
| `carla@teste.com` | mãe da **Luísa** (outra família, prematura) | tudo na Luísa, nada no Marcos |

### Comandos do backend no dia a dia

Rode sempre dentro da pasta `backend`:

```bash
docker compose up -d            # liga (rápido depois da primeira vez)
docker compose down             # desliga (os dados continuam salvos)
docker compose ps               # mostra o que está rodando
docker compose logs -f api      # mostra os logs/erros da API (Ctrl+C para sair)
docker compose down -v          # desliga E APAGA o banco (recria do zero na próxima subida)
docker compose up -d --build    # depois de dar pull com mudanças no backend
```

- **Rotas disponíveis e o que cada uma devolve:** [`backend/ROTAS.md`](backend/ROTAS.md)
- **Detalhes técnicos do backend:** [`backend/README.md`](backend/README.md)

---

## 4. Rodar o app Flutter

Na **pasta raiz** do projeto (não dentro de `backend`):

```bash
flutter pub get
flutter run
```

O `flutter run` pergunta em qual dispositivo rodar. Para escolher direto:

```bash
flutter devices              # lista os dispositivos disponíveis
flutter run -d chrome        # navegador
flutter run -d windows       # app de Windows
flutter run -d emulator-5554 # emulador Android (o nome aparece no "flutter devices")
```

**Emulador Android:** Android Studio → **Device Manager** → crie um aparelho (ex.: Pixel) → ▶ para ligar.
**Celular físico Android:** ative **Opções do desenvolvedor → Depuração USB** e conecte no cabo.

Com o app rodando, no terminal:
- `r` recarrega na hora (hot reload);
- `R` reinicia o app;
- `q` fecha.

---

## 5. Ligar o app à API

O endereço da API muda conforme **onde o app está rodando**:

| App rodando em | Endereço da API |
|---|---|
| Chrome ou Windows (mesmo PC do Docker) | `http://localhost:8000` |
| **Emulador Android** | `http://10.0.2.2:8000` (é o "localhost" do PC visto de dentro do emulador) |
| Celular físico na mesma rede Wi-Fi | `http://<IP do PC>:8000`. Descubra o IP com `ipconfig` (Windows) ou `ip a` (Linux), ex.: `http://192.168.0.15:8000`. Libere o Docker no firewall do Windows (rede privada) |

Fluxo básico de uso da API no app:
1. `POST /api/v1/auth/login` com `{"email": ..., "password": ...}` devolve um `access_token`.
2. Envie o token em todas as outras chamadas, no cabeçalho `Authorization: Bearer <token>`.
3. As fotos (`media[].url`) também precisam do token:
   ```dart
   Image.network('$baseUrl${media.url}', headers: {'Authorization': 'Bearer $token'})
   ```

> **Android e HTTP:** o Android bloqueia `http://` (sem S) por padrão. Para testar com a API local,
> adicione `android:usesCleartextTraffic="true"` na tag `<application>` de
> `android/app/src/main/AndroidManifest.xml`. Use só em desenvolvimento.

---

## 6. Dia a dia com o Git

1. **Antes de começar a trabalhar, atualize:** GitHub Desktop → **Fetch origin** → **Pull origin**, ou `git pull` no terminal.
2. **Crie uma branch para a sua tarefa** em vez de mexer direto na `main`: GitHub Desktop → **Current branch → New branch** (ex.: `feature/tela-vacinas`).
3. **Faça commits pequenos**, com mensagens claras (ex.: "Adiciona tela de vacinas").
4. **Envie (Push)** e abra um **Pull Request** para a `main` no GitHub.
5. **Se o pull trouxe mudanças:**
   - no **backend**: rode `docker compose up -d --build` dentro de `backend/`;
   - se mudou algo em `backend/db/init/`, rode antes `docker compose down -v`;
   - no **app**: rode `flutter pub get`.

**Não envie para o Git:** o arquivo `backend/.env` (senhas), as pastas `build/` e `.dart_tool/`, e arquivos gerados pelo `flutter pub get`. O `.gitignore` já cuida disso.

---

## 7. Problemas comuns

### Docker

| Problema | Solução |
|---|---|
| **"WSL is not installed"** ou *wsl is not installed* | PowerShell como administrador: `wsl --install` e **reinicie o PC** |
| `wsl --install` só mostra a ajuda, ou diz que já está instalado | `wsl --update` e depois `wsl --install --no-distribution`, e reinicie |
| Erro citando **virtualização** ou `0x80370102` | A virtualização está desligada na BIOS. Confira em Gerenciador de Tarefas → Desempenho → CPU → *Virtualização*. Para ligar, entre na BIOS (Dell: F2 ao ligar) e ative **Virtualization Technology / Intel VT-x / AMD-V** |
| O comando `wsl` não é reconhecido | PowerShell como admin: `dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart` e `dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart`, depois reinicie |
| `docker: command not found` ou *cannot connect to the Docker daemon* | O Docker Desktop não está aberto. Abra e espere o *Engine running* |
| `port is already allocated` (5432, 8000 ou 5050) | Algo já usa essa porta, geralmente um PostgreSQL instalado no PC (porta 5432). Pare esse serviço (Windows: *Serviços* → postgresql → Parar) ou troque a porta da esquerda em `backend/docker-compose.yml` (ex.: `"5433:5432"`) |
| `no configuration file provided` | Você não está dentro da pasta `backend`. Rode `cd backend` |
| A API não abre em `localhost:8000` | `docker compose logs api` mostra o erro. Mande o print para o grupo |
| Mudei um `.sql` e nada mudou | Os scripts só rodam na criação do banco: `docker compose down -v` e depois `docker compose up -d` |

### Flutter

| Problema | Solução |
|---|---|
| `The current Dart SDK version is X... requires ^3.13.0` | Atualize o Flutter: `flutter upgrade` |
| Erro de compilação no pacote `flutter_rounded_date_picker` | Esse pacote é incompatível com versões novas do Flutter. Troque o seletor de data por `showDatePicker`, que é nativo do Flutter |
| Mudanças estranhas depois de um pull | `flutter clean` e depois `flutter pub get` |
| Emulador não aparece no `flutter devices` | Ligue o emulador pelo Android Studio (Device Manager) antes de rodar |
| App no emulador não conecta na API | Use `http://10.0.2.2:8000` (não `localhost`) e veja o aviso sobre HTTP na seção 5 |
| Projeto dentro do OneDrive dá erros aleatórios | Mova a pasta para fora do OneDrive (ex.: `C:\projetos\`) |

---

Dúvidas? Fale no grupo do projeto.
