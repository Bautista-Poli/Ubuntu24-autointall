# Autoinstall Ubuntu 24.04 Desktop (notebooks)

Instalación desatendida desde pendrive: usuario `allaria`, disco cifrado
(LVM + LUKS), Ubuntu Pro y registro en Landscape SaaS. En el primer arranque
el equipo pasa a llamarse `nb-<número de serie>`.

## Pasos

1. Copiar `.env.example` a `.env` y completarlo.
2. Generar el hash de la contraseña del usuario y pegarlo en `PASSWORD_HASH`:

   ```bash
   openssl passwd -6
   ```

3. Generar el archivo (funciona en Git Bash):

   ```bash
   ./build.sh
   ```

4. Grabar la ISO de Ubuntu 24.04.5.1 Desktop en el pendrive con Rufus, en **modo ISO**.
5. Copiar `build/autoinstall.yaml` a la raíz del pendrive.
6. Bootear la notebook desde el pendrive (en ASUS, con `Esc`) y elegir la
   instalación automatizada.
7. Dejar la notebook con red por cable en el primer arranque: ahí se ejecutan
   `pro attach` y el registro en Landscape, una sola vez.
8. Después del primer arranque, cambiar la passphrase LUKS. La partición
   cifrada es la que `lsblk -f` muestra como `crypto_LUKS`:

   ```bash
   sudo cryptsetup luksChangeKey /dev/nvme0n1p3
   ```

## Secretos

`.env`, `build/` y el pendrive contienen la passphrase LUKS, la clave de
Landscape y el token de Ubuntu Pro en texto plano. `.env` y `build/` no se
commitean; el pendrive hay que guardarlo o borrarlo después de usarlo.
