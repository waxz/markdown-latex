---
lang: "en"
CJKmainfont: "IPAMincho" # Correct property for Japanese CJK fonts
bibliography: references.bib
csl: /csl/ieee.csl

# Add this directly to your root level YAML parameters
titlepage-rule-height: 0
titlepage: false
disable-header-and-footer: true
geometry: "left=0.5cm,right=0.5cm,top=0.5cm,bottom=0.5cm"
listings-disable-line-numbers: true # Eisvogel's native hook to strip numbers


header-includes:
  - \usepackage{titlesec}
  - \usepackage{parskip}
  - \setlength{\parskip}{0.25em} # Slightly more compact paragraph gap
  
  # Fine-tuning header spaces even further
  - \titleformat{\section}{\Huge\bfseries}{\thesection}{1em}{}
  - \titlespacing*{\section}{0pt}{1.2ex plus .1ex minus .1ex}{0.3ex plus .1ex}
  - \titleformat{\subsection}{\Large\bfseries}{\thesubsection}{1em}{}
  - \titlespacing*{\subsection}{0pt}{1.0ex plus .1ex minus .1ex}{0.2ex plus .1ex}
  - \titleformat{\subsubsection}{\large\bfseries}{\thesubsubsection}{1em}{}
  - \titlespacing*{\subsubsection}{0pt}{0.8ex plus .1ex minus .1ex}{0.2ex plus .1ex}
  
  # Shrink vertical whitespace around code listings environments
  - \usepackage{etoolbox}
  - \AtBeginEnvironment{snugshade}{\vspace{-1.5ex}} 
  - \AfterEndEnvironment{snugshade}{\vspace{-1.5ex}}

...


\begin{center}
  \vspace{-1.5em}
  {\LARGE\bfseries Markdown Latex Template} \\[0.3em]
  {\large Z}
  \vspace{-1.0em}
\end{center}
 


# Pandoc LaTeX PDF Generation Engine
A streamlined, Docker-isolated build system designed to instantly compile Markdown documents into beautiful PDFs using Pandoc, the Eisvogel template, and local Citation Style Language (CSL) engines[@pandoc2026manual].

LaTeX（ラテフ、ラテックなど。詳細は後述）とは、レスリー・ランポートによって開発されたテキストベースの組版処理システムである。電子組版ソフトウェアTeXにマクロパッケージを組み込むことによって構築されており、単体のTeXに比べて、より手軽に組版を行うことができるようになっている。LaTeXと表記できない場合は「LaTeX」と表記する


## Installation & Setup
Follow these steps sequentially to configure the global compilation system on your machine.

### Step 1: Create Global Directories & Download CSL Styles
Run the following commands to initialize your global configuration workspace and download your preferred citation style repositories:
```bash
# Create global configuration space
mkdir -p ~/.config/pandoc/csl

# Download target citation style sheets
curl -sSL "https://raw.githubusercontent.com/citation-style-language/styles/master/ieee.csl" -o ~/.config/pandoc/csl/ieee.csl
curl -sSL "https://raw.githubusercontent.com/citation-style-language/styles/master/apa.csl" -o ~/.config/pandoc/csl/apa.csl
curl -sSL "https://raw.githubusercontent.com/citation-style-language/styles/master/chicago-note-bibliography.csl" -o ~/.config/pandoc/csl/chicago-note-bibliography.csl
```

```bash
# Create a local shared directory for typography assets
mkdir -p ~/.config/pandoc/fonts

# Download the authentic, raw Noto Sans CJK Regular file from Google Fonts source trees
curl -sSL "https://github.com" -o ~/.config/pandoc/fonts/NotoSansCJK-Regular.ttc

```

### Step 2: Configure Docker Compose
Create a global orchestration template at `~/.config/pandoc/docker-compose.yml` and paste the following environment configuration:

```yaml
services:
  pandoc:
    image: pandoc/extra:latest
    volumes:
      - "${PANDOC_WD:-.}:/data"
      - "${HOME}/.config/pandoc/csl:/csl:ro"
    user: "${UID:-1000}:${GID:-1000}"
    entrypoint: ["pandoc"]

```
### Step 3: Register Terminal Aliases
Add these production-tested wrapper pipelines directly to your shell configuration profile (`~/.bashrc` or `~/.zshrc`), then refresh your environment using `source ~/.bashrc`.

```bash
# Core function to execute Pandoc in a specific working directory context
function pandock() {
  export UID=$(id -u)
  export GID=$(id -g)
  
  # Explicitly separate the directory mount from the Pandoc arguments
  local target_dir="$1"

  shift # Remove only the directory path. Now $@ contains exact pandoc arguments.

  export PANDOC_WD="$target_dir"
  local COMPOSE_FILE="$HOME/.config/pandoc/docker-compose.yml"

  # Pass $@ cleanly to the container
  docker compose -f "$COMPOSE_FILE" run --rm  pandoc "$@"
}

# PDF compiler that isolates the folder environment automatically
function mkpdf() {
  if [ -z "$1" ]; then
    echo "Usage: mkpdf <path/to/markdown_file.md>"
    return 1
  fi

  local file_name=$1
  if [[ ! -f "$file_name" ]];then
      echo "$file_name not found"
    return 1
  fi
  # 1. Extract the absolute path of the directory containing the file
  local file_dir=$(cd "$(dirname "$1")" && pwd)
  
  # 2. Extract just the file name (e.g., "note.md")
  local file_name=$(basename "$1")

  # 3. Extract and verify the extension is strictly lowercase '.md'
  local ext="${file_name##*.}"
  if [ "$ext" != "md" ]; then
    echo "Error: Target file must have a '.md' extension. Found: '.$ext'"
    return 1
  fi

  
  # 4. Define the output file name (e.g., "note.pdf")
  local output_name="${file_name%.*}.pdf"

  # Pass file_dir first so pandock maps it to /data, 
  # then pass file_name so pandoc compiles it right from the working directory root.
  pandock "$file_dir" "$file_name" \
    -o "$output_name" \
    --template=eisvogel \
    --syntax-highlighting idiomatic\
    --citeproc
}

```



## Document Structure Example
To compile a document, configure the front-matter block at the top of your markdown document exactly like the template below to ensure tight formatting, disabled line numbering grids, and proper citation lookups:


```bash
# make a pdf
mkpdf ./README.md
```



# References
