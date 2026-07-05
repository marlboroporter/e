install(){
    # cli
    npm i -g cline
}

setenv='
export CLINE_API_PROVIDER="ollama"
export CLINE_MODEL="qwen3-coder:30b"
export OLLAMA_BASE_URL="http://localhost:11434"
'

