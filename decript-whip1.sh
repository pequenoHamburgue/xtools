#!/bin/bash

# Dependências
command -v whiptail >/dev/null || { echo "whiptail não instalado"; exit 1; }
command -v openssl  >/dev/null || { echo "openssl não instalado"; exit 1; }
command -v tar      >/dev/null || { echo "tar não instalado"; exit 1; }

# Lista arquivos .enc
MENU_ITEMS=()
while IFS= read -r f; do
    MENU_ITEMS+=("$f" "Arquivo criptografado")
done < <(find . -maxdepth 1 -type f -name "*.enc" -printf "%f\n")

if [ ${#MENU_ITEMS[@]} -eq 0 ]; then
    whiptail --msgbox "Nenhum arquivo .enc encontrado" 8 45
    exit 1
fi

# Seleção
ENCFILE=$(whiptail --title "Descriptografar" \
--menu "Selecione o arquivo" 20 70 10 \
"${MENU_ITEMS[@]}" \
3>&1 1>&2 2>&3)

[ $? -ne 0 ] && exit 1

# Diretório de destino
DEST=$(whiptail --inputbox "Diretório de destino" 10 60 "$PWD" \
3>&1 1>&2 2>&3)

[ $? -ne 0 ] && exit 1

mkdir -p "$DEST" || {
    whiptail --msgbox "Não foi possível criar o diretório" 8 50
    exit 1
}

# Confirmação
whiptail --yesno "Descriptografar:\n$ENCFILE\n\nDestino:\n$DEST" 12 60
[ $? -ne 0 ] && exit 1

# Descriptografia
cd "$DEST" || exit 1

openssl enc -d -aes-256-cbc -pbkdf2 -in "$OLDPWD/$ENCFILE" | tar -xz

if [ $? -eq 0 ]; then
    whiptail --msgbox "Descriptografia concluída" 8 40
else
    whiptail --msgbox "Erro: senha incorreta ou arquivo corrompido" 10 60
fi
