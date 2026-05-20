# JuliOS TODO

Objetivo: crear una distribucion Linux minimalista mediante prompts, enfocada en desarrollo web, auditoria web defensiva y pentesting autorizado.

Decision actual: JuliOS parte como una imagen QEMU preinstalada basada en Alpine Linux, con XFCE, terminal-first, estetica hacker oscura y herramientas para desarrollo/auditoria web.

## 1. Definir la vision

- [x] Escribir una descripcion corta de JuliOS: que es, para quien es y que no intenta ser.
- [x] Definir el perfil de usuario principal: desarrollador web, estudiante, maker, equipo interno, etc.
- [x] Decidir si sera una distro instalable, una imagen live, una VM reproducible o un entorno tipo container.
- [x] Definir el nivel de minimalismo: solo terminal, escritorio liviano, navegador incluido, o entorno grafico completo.
- [x] Elegir una filosofia de uso: rapido para prototipar, estable para trabajar, o educativo para aprender Linux.

## 2. Elegir la base tecnica

- [ ] Comparar enfoques posibles:
  - [ ] Linux From Scratch.
  - [ ] Buildroot.
  - [ ] Yocto.
  - [ ] Debian/Ubuntu minimal remix.
  - [ ] Arch ISO personalizada.
  - [ ] Alpine Linux personalizada.
  - [ ] NixOS minimal.
- [x] Elegir una base inicial para el primer prototipo.
- [x] Documentar por que se eligio esa base.
- [x] Definir arquitectura objetivo: x86_64 primero, ARM despues si vale la pena.
- [x] Decidir formato de salida: ISO, qcow2, raw image, Docker/OCI o Vagrant box.

## 3. Definir el stack web incluido

- [ ] Shell y herramientas base:
  - [x] bash o zsh.
  - [x] git.
  - [x] curl.
  - [x] wget.
  - [x] openssh.
  - [x] tmux.
  - [x] unzip.
- [ ] Runtime web:
  - [x] Node.js LTS.
  - [x] npm.
  - [ ] pnpm.
  - [ ] bun.
  - [ ] Deno.
- [ ] Herramientas frontend:
  - [x] Vite.
  - [x] TypeScript.
  - [ ] ESLint.
  - [ ] Prettier.
- [ ] Backend y API:
  - [x] Python.
  - [ ] uv.
  - [x] Go.
  - [x] SQLite.
  - [x] PostgreSQL client.
  - [x] Redis client.
- [ ] Navegadores y testing:
  - [x] Chromium o Firefox.
  - [ ] Playwright dependencies.
  - [ ] Lighthouse CLI.
- [ ] Editor:
  - [x] Neovim minimo.
  - [ ] VS Code o code-server opcional.

## 4. Diseno del sistema

- [x] Definir usuario por defecto y permisos.
- [x] Definir estructura inicial de directorios para proyectos web.
- [x] Crear alias y configuraciones shell para desarrollo web.
- [ ] Configurar Git con defaults utiles.
- [x] Definir servicio SSH opcional.
- [ ] Decidir si incluir Docker, Podman o ninguno en el primer prototipo.
- [ ] Definir estrategia de actualizaciones.
- [ ] Definir que paquetes quedan explicitamente fuera para mantenerlo minimo.

## 5. Automatizacion por prompts

- [x] Crear una carpeta `prompts/`.
- [x] Escribir prompt maestro para generar la distro.
- [ ] Escribir prompts pequenos por modulo:
  - [ ] Seleccion de base Linux.
  - [ ] Lista de paquetes.
  - [ ] Scripts de build.
  - [ ] Configuracion shell.
  - [ ] Imagen ISO.
  - [ ] Validacion en VM.
- [ ] Definir reglas para que la IA no cambie decisiones base sin registrarlo.
- [x] Crear una bitacora `DECISIONS.md` para registrar decisiones tecnicas.
- [x] Crear una bitacora `EXPERIMENTS.md` para pruebas fallidas y aprendizajes.

## 6. Primer prototipo

- [x] Crear script inicial de build.
- [x] Generar una imagen minima booteable.
- [x] Probar arranque en QEMU.
- [x] Verificar login.
- [x] Verificar red.
- [x] Verificar git.
- [x] Verificar Node.js.
- [x] Crear y correr una app Vite de prueba.
- [x] Abrir la app desde el host.
- [x] Medir tamano final de la imagen.
- [ ] Medir tiempo de arranque.

## 7. Experiencia de desarrollo

- [x] Crear comando `julios new app` o equivalente.
- [x] Crear template minimo para app web.
- [ ] Crear template para API.
- [x] Crear script para levantar entorno dev.
- [x] Agregar mensaje de bienvenida con comandos utiles.
- [x] Crear documentacion rapida dentro del sistema.
- [x] Definir tema visual si se incluye entorno grafico.

## 8. Validacion

- [x] Checklist de arranque limpio.
- [x] Checklist de red.
- [x] Checklist de herramientas web.
- [ ] Checklist de seguridad basica.
- [ ] Checklist de tamano.
- [x] Checklist de reproducibilidad.
- [ ] Crear pruebas automatizadas con QEMU cuando sea posible.

## 9. Documentacion

- [x] Crear `README.md` con objetivo, estado y como probar.
- [x] Crear guia de build.
- [x] Crear guia de desarrollo.
- [ ] Crear guia de decisiones tecnicas.
- [x] Crear changelog.
- [x] Documentar requisitos del host para construir JuliOS.

## 11. Publicacion alpha

- [x] Fijar version `0.1.0-alpha.1`.
- [x] Documentar artefactos publicables.
- [x] Generar checksums SHA-256.
- [x] Aclarar que esta alpha es ARM64/aarch64 para Apple Silicon.
- [x] Aclarar que x86_64 queda para la siguiente iteracion.

## 10. Preguntas abiertas

- [x] Queremos escritorio grafico o solo terminal?
- [x] Queremos navegador incluido o se usara desde el host?
- [x] El foco es aprender como se arma una distro o producir una herramienta usable?
- [x] Debe instalarse en hardware real o basta con VM?
- [x] Debe ser ultra minimalista o comoda para desarrollo diario?
- [ ] Que nombre definitivo tendra la distro?
