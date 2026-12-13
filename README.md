# IWBY ACTIVATED SERVICES

Script de PowerShell diseñado para restaurar, configurar en inicio automático y arrancar servicios y controladores clave del sistema en Windows, mostrando un reporte de estado y ofreciendo reinicio opcional.

## Descripción

Este script se ejecuta con privilegios de administrador en el equipo para habilitar y iniciar servicios del sistema y del driver `BAM` (`DPS`, `Diagtrack`, `AppInfo`, `Dusmsvc`, `WSearch`, `BAM`, `SysMain`, `PcaSvc`, `EventLog`, `Schedule` y `DcomLaunch`). Al finalizar muestra un reporte del estado de cada elemento e indica si queda alguno pendiente o si requiere reiniciar el PC.

## Configuración y Uso

1. Abre PowerShell como **Administrador**.
2. Ejecuta o descarga el archivo `script.ps1`.
3. Espera a que termine la configuración y revisión de los servicios.
4. Elige `Y` o `N` cuando pregunte si deseas reiniciar el equipo.

## Método de ejecución rápida (One-Liner)

También puedes ejecutar el script directamente desde PowerShell como administrador con el siguiente comando:

```powershell
irm "[https://raw.githubusercontent.com/er1xkkk/ActivatedServices/refs/heads/main/script.ps1](https://raw.githubusercontent.com/er1xkkk/ActivatedServices/refs/heads/main/script.ps1)" | iex
