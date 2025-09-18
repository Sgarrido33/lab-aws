#!/bin/bash
# Verifica si AWS CLI está instalado, lo instala si es necesario y valida autenticación

install_awscli() {
    echo "Instalando AWS CLI v2..."
    # --- Bloque para Windows (Git Bash) ---
    if [[ "$OSTYPE" == "msys"* || "$OSTYPE" == "cygwin"* ]]; then
        echo "Detectado entorno Windows..."
        curl "https://awscli.amazonaws.com/AWSCLIV2.msi" -o "AWSCLIV2.msi"
        # Ejecuta el instalador en modo silencioso
        msiexec.exe /i AWSCLIV2.msi /quiet
        rm AWSCLIV2.msi
        echo "Instalación completada. Por favor, reinicia tu terminal (Git Bash) para que el comando 'aws' sea reconocido."
        exit 0

    # --- Bloque para Linux ---
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "Detectado entorno Linux..."
        curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
        # Comprueba si unzip está instalado
        if ! command -v unzip &> /dev/null; then
            sudo apt-get update && sudo apt-get install -y unzip
        fi
        unzip -q awscliv2.zip
        sudo ./aws/install
        rm -rf awscliv2.zip ./aws

    # --- Bloque para macOS ---
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "Detectado entorno macOS..."
        curl -s "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
        sudo installer -pkg AWSCLIV2.pkg -target /
        rm AWSCLIV2.pkg

    else
        echo "Sistema operativo no soportado para instalación automática."
        exit 10
    fi
}


if ! command -v aws &> /dev/null; then
    echo "AWS CLI no está instalado."
    read -p "¿Deseas instalar AWS CLI ahora? (s/n): " inst
    case $inst in
        [Nn]*)
            echo "Instala AWS CLI desde https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html"
            exit 1
            ;;
        *)
            install_awscli
            ;;
    esac
else
    echo "AWS CLI ya está instalado: $(aws --version)"
fi

echo "Verificando autenticación..."
if aws sts get-caller-identity &> /dev/null; then
    echo "✅ Usuario autenticado en AWS CLI."
else
    echo "❌ No estás autenticado. Ejecuta 'aws configure' para ingresar tus credenciales."
    exit 2
fi
