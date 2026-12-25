# Spotify Gwen Theme

Tema personalizado da **Gwen** para o Spotify Desktop via [Spicetify](https://github.com/spicetify/cli), com paleta extraída diretamente da arte, barra do player flutuante em efeito de vidro e espaço limpo ("Hero") na tela inicial.

![Preview do Spotify Gwen Theme](docs/preview.jpg)

## Recursos

- **Paleta fiel à arte da Gwen** com dois esquemas de cores:
  - **`Hallowed`** *(padrão)* — fundo índigo profundo (`#10022b`), névoa púrpura (`#29026d` / `#3b0298`), ciano elétrico (`#25e1fb` / `#4ef5fe`) e detalhes lavanda (`#e6aefb`).
  - **`Mist`** — variação com tons roxos ligeiramente mais claros (`#1a063b` / `#340185`).
- **Barra do player flutuante em vidro** (`backdrop-filter: blur`), cantos arredondados (`18px`), borda ciano brilhante e pulso suave enquanto a música está tocando (`theme.js`).
- **Área "Hero" limpa na Home** para destacar a arte da Gwen sem cards cobrindo o rosto (role para baixo para ver atalhos, lançamentos e recentes normalmente).
- **Barra de progresso e volume** em gradiente lavanda → ciano elétrico com brilho.
- **Compatível com o Spicetify Marketplace**.

## Pré-requisito

- **Spotify Desktop** instalado pelo site oficial (a versão da Microsoft Store não é compatível com o Spicetify).

## Instalação rápida (1 comando)

Abra o **PowerShell normal** *(sem Administrador)* e rode:

```powershell
iwr -useb https://raw.githubusercontent.com/PedroCasado15/SpotifyGwenTheme/main/install.ps1 | iex
```

O script verifica/instala o Spicetify via `winget` (se necessário), baixa os arquivos do tema para `%APPDATA%\spicetify\Themes\Gwen`, aplica as configurações e executa `spicetify backup apply` (ou `spicetify apply` se você já tiver backup).

Depois, reinicie o Spotify ou aperte **`Ctrl + Shift + R`**.

### Para atualizar o tema

Quando houver novidades neste repositório, basta rodar o mesmo comando acima novamente!

## Instalação manual (ou via `git clone`)

```powershell
git clone https://github.com/PedroCasado15/SpotifyGwenTheme.git
cd SpotifyGwenTheme
.\install.ps1
```

Opções extras (defina antes de rodar o instalador):

```powershell
$env:GWEN_SCHEME = "Mist"            # Usa o esquema Mist em vez de Hallowed
$env:GWEN_WITH_MARKETPLACE = "1"     # Também instala o Spicetify Marketplace
```

## Paleta principal (`Hallowed`)

| Papel | Hex |
|---|---|
| Fundo principal (`main`) | `#10022b` |
| Barra lateral (`sidebar`) | `#090118` |
| Player (`player`) | `#1b0225` |
| Destaque (`highlight`) | `#29026d` / `#3b0298` |
| Ciano / Botões (`button`) | `#25e1fb` / `#4ef5fe` |
| Lavanda / Seleção | `#e6aefb` |
| Acento rosado (`notification-error`) | `#e38692` |

## Ajustes rápidos

Edite as variáveis no topo de `user.css` e rode `spicetify apply`:

```css
--gwen-bg-opacity: 0.78;        /* Intensidade da arte da Gwen */
--gwen-home-hero-height: 330px; /* Altura do espaço livre no topo da Home */
--gwen-glass-blur: 24px;        /* Intensidade do blur do player */
```

Trocar de esquema de cores:

```powershell
spicetify config color_scheme Mist; spicetify apply
spicetify config color_scheme Hallowed; spicetify apply
```

## Desinstalar

```powershell
spicetify config current_theme ""
spicetify apply
```

*(Para remover tambem o Spicetify do Spotify, use `spicetify restore`.)*
