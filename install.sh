#!/data/data/com.termux/files/usr/bin/bash

clear
echo "=================================================="
echo "  🚀 CYBERDECK MASTER INSTALLER "
echo "  Convirtiendo tu Android en un Linux Hacker..."
echo "=================================================="
echo ""

# 1. Preparar Termux
echo "⚙️  [1/6] Preparando Termux..."
pkg update -y && pkg upgrade -y
pkg install proot-distro tmux wget curl -y

# 2. Instalar Debian
echo " [2/6] Instalando Debian (tardará unos minutos)..."
proot-distro install debian

# 3. Configurar Debian (Instalar paquetes y UI)
echo "️  [3/6] Instalando i3wm, Firefox y configurando la UI..."
proot-distro login debian -- bash << 'DEBIAN_EOF'
apt update && apt upgrade -y

# Crear usuario cyber
useradd -m -s /bin/bash cyber
echo "cyber:1234" | chpasswd
usermod -aG sudo cyber
echo "cyber ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Instalar todo (Usamos Adwaita porque Papirus se cuelga en proot)
apt install -y sudo picom rofi nitrogen lxappearance arc-theme adwaita-icon-theme xfce4-terminal i3-wm i3status dbus-x11 firefox-esr xterm x11-apps fonts-noto fonts-dejavu fonts-liberation fonts-font-awesome feh jq curl wget nano htop neofetch git

# Configurar i3wm (Tema oscuro One Dark)
mkdir -p /home/cyber/.config/i3
cat > /home/cyber/.config/i3/config << "I3EOF"
set \$mod Mod1
font pango:monospace 10

exec --no-startup-id picom -b
exec --no-startup-id nitrogen --restore

bindsym \$mod+Return exec xfce4-terminal
bindsym \$mod+d exec rofi -show drun -show-icons
bindsym \$mod+Shift+q kill
bindsym \$mod+Shift+r reload
bindsym \$mod+Shift+e exec "i3-nagbar -t warning -m ¿Salir de i3? -B Si i3-msg exit"

bindsym \$mod+j focus left
bindsym \$mod+k focus down
bindsym \$mod+l focus up
bindsym \$mod+semicolon focus right

bar {
    status_command i3status
    font pango:monospace 9
    colors {
        background #282c34
        statusline #abb2bf
        separator #5c6370
        focused_workspace #61afef #61afef #282c34
        active_workspace #5c6370 #5c6370 #282c34
        inactive_workspace #3e4452 #3e4452 #282c34
        urgent_workspace #e06c75 #e06c75 #282c34
    }
}
I3EOF

# Configurar Picom (Transparencias)
mkdir -p /home/cyber/.config/picom
cat > /home/cyber/.config/picom/picom.conf << "PICOMEOF"
backend = "glx";
vsync = true;
shadow = true;
shadow-radius = 12;
shadow-opacity = 0.6;
inactive-opacity = 0.85;
active-opacity = 1.0;
PICOMEOF

# Configurar GTK (Tema oscuro)
mkdir -p /home/cyber/.config/gtk-3.0
cat > /home/cyber/.config/gtk-3.0/settings.ini << "GTKEOF"
[Settings]
gtk-theme-name=Arc-Dark
gtk-icon-theme-name=Adwaita
gtk-font-name=DejaVu Sans 10
GTKEOF

echo "✅ Debian configurado correctamente."
DEBIAN_EOF

# 4. Crear el script de inicio robusto
echo "🚀 [4/6] Creando el motor de arranque..."
cat > ~/start-cyberdeck.sh << 'STARTEOF'
#!/data/data/com.termux/files/usr/bin/bash

# Limpiar procesos basura anteriores
pkill -f termux-x11 2>/dev/null
pkill -f i3 2>/dev/null
pkill -f proot 2>/dev/null
sleep 2

# Iniciar servidor X11 (usamos ~/ en vez de /tmp para evitar permisos)
termux-x11 :0 -listen tcp -ac > ~/x11.log 2>&1 &
sleep 4

# Iniciar i3wm (sin dbus-launch para evitar que se muera)
proot-distro login debian --user cyber -- bash -c "
    export DISPLAY=127.0.0.1:0
    i3
" > ~/i3.log 2>&1 &
sleep 5

# Abrir la app visual
am start -n com.termux.x11/com.termux.x11.MainActivity
STARTEOF
chmod +x ~/start-cyberdeck.sh

# 5. Crear alias mágicos
echo "⌨️  [5/6] Configurando atajos de teclado..."
echo "alias cyber='bash ~/start-cyberdeck.sh'" >> ~/.bashrc
echo "alias matar-cyber='pkill -f termux-x11; pkill -f i3; pkill -f proot'" >> ~/.bashrc

# 6. Finalizar
echo " [6/6] ¡Instalación completada!"
echo ""
echo "=================================================="
echo "  ✅ ¡CYBERDECK INSTALADO CON ÉXITO!"
echo "=================================================="
echo ""
echo "  📱 CÓMO USARLO:"
echo "  1. Cierra y vuelve a abrir Termux."
echo "  2. Escribe: cyber"
echo "  3. Abre la app Termux:X11"
echo ""
echo "  ⌨️  ATAJOS:"
echo "  Alt + Enter  -> Terminal"
echo "  Alt + D      -> Menú de Apps"
echo "  Alt + Shift+Q-> Cerrar ventana"
echo "=================================================="
