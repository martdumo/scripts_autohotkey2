# Deletreador de Números - AutoHotkey v2

[![AutoHotkey](https://img.shields.io/badge/AutoHotkey-v2.0-red.svg)](https://www.autohotkey.com/)
[![Platform](https://img.shields.io/badge/Platform-Windows-blue.svg)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> Conversor de números a texto en español con formato de moneda para Windows

![Deletreador de Números](deletreador_de_numeros.png)

## 📖 Descripción

**Deletreador de Números** es un script de AutoHotkey v2.0 que convierte números a texto en español con formato legal/moneda. Ideal para redactar cheques, documentos legales o cualquier situación donde necesites expresar números en palabras.

### Ejemplo de uso

```
Entrada:  1234,56
Salida:   PESOS MIL DOSCIENTOS TREINTA Y CUATRO con CINCUENTA Y SEIS centavos ($1.234,56.-)
```

## ✨ Características

- ✅ Convierte números a texto en español
- ✅ Soporta números grandes (hasta quintillones)
- ✅ Formato de moneda argentino/latinoamericano
- ✅ Manejo automático de decimales (centavos)
- ✅ Correcciones automáticas de género y número
- ✅ Formateo de números con separadores de miles
- ✅ InputBox para ingreso sencillo de valores

## 🚀 Instalación

### Requisitos previos

- **Windows** (7/8/10/11)
- **[AutoHotkey v2.0](https://www.autohotkey.com/download/)** instalado

### Pasos

1. Clona o descarga este repositorio:
   ```bash
   git clone https://github.com/martdumo/scripts_autohotkey2.git
   ```

2. Navega a la carpeta del script:
   ```bash
   cd scripts_autohotkey_publicos
   ```

3. Ejecuta el script `deletreador_de_numeros.ahk` con AutoHotkey v2.0

## 📖 Uso

1. Ejecuta el script `deletreador_de_numeros.ahk`
2. Presiona **`Alt + L`** para activar el deletreador
3. Ingresa el número con coma como separador decimal (ej: `13.234,34`)
4. El texto formateado se enviará automáticamente donde tengas el cursor

### Formato de entrada

| Entrada válida | Descripción |
|---------------|-------------|
| `1234,56` | Número con decimales |
| `1234` | Número entero (se agrega `,00` automáticamente) |
| `13.234,34` | Número con separador de miles |
| `$1.234,34` | Se eliminan caracteres no numéricos automáticamente |

## 🔧 Funciones principales

### `deletreador_de_numeros()`
Función principal que solicita el número al usuario y envía el texto convertido.

### `Spell(n)`
Convierte un número entero a palabras en español. Soporta hasta quintillones.

### `Spell_c(centavos)`
Convierte la parte decimal (centavos) a palabras.

### `PrettyNumber(n)`
Formatea números con puntos como separadores de miles (ej: `1234567` → `1.234.567`).

## 📝 Ejemplos adicionales

| Número | Texto |
|--------|-------|
| `100` | PESOS CIEN con CERO centavos ($100,00.-) |
| `1.000` | PESOS MIL con CERO centavos ($1.000,00.-) |
| `1.000.000` | PESOS UN MILLÓN con CERO centavos ($1.000.000,00.-) |
| `123.456,78` | PESOS CIENTO VEINTITRÉS MIL CUATROCIENTOS CINCUENTA Y SEIS con SETENTA Y OCHO centavos ($123.456,78.-) |

## ⌨️ Atajos de teclado

| Atajo | Acción |
|-------|--------|
| `Alt + L` | Ejecutar el deletreador de números |

## 🛠️ Desarrollo

El script está escrito en **AutoHotkey v2.0** y utiliza:

- Expresiones regulares para validación y formateo
- Variables estáticas para la conversión numérica
- Recursividad para manejar números grandes

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

## 👤 Autor

**martdumo**

Repositorio: [github.com/martdumo/scripts_autohotkey2](https://github.com/martdumo/scripts_autohotkey2)

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Si encuentras algún bug o tienes una sugerencia, por favor abre un issue o envía un pull request.

---

## 🎙️ Repetidor de Macros - Grabadora de Secuencias

> Grabadora y reproductora de macros con captura de teclado y mouse

### Descripción

**Repetidor** es un script de AutoHotkey v2.0 que permite grabar secuencias de teclado y mouse, guardarlas en archivos y reproducirlas posteriormente. Ideal para automatizar tareas repetitivas.

### ⌨️ Atajos de teclado

| Atajo | Acción |
|-------|--------|
| `Ctrl + Alt + R` | Iniciar / Detener grabación |
| `Ctrl + Alt + T` | Reproducir última macro cargada |
| `Ctrl + Alt + A` | Cargar archivo de macro (.txt) |

### ✨ Características

- ✅ Captura de eventos de teclado (KeyDown / KeyUp)
- ✅ Captura de clicks del mouse (izquierdo, derecho, central, rueda)
- ✅ Guarda delays entre acciones para reproducción fiel
- ✅ Coordenadas relativas a la ventana activa
- ✅ Guarda macros en archivos `.txt` con timestamp
- ✅ Permite cargar macros guardadas
- ✅ Limpieza automática de teclas de parada al final de la grabación

### 📁 Formato de archivo

Los archivos de macro usan este formato:

```
M|Left|500|300|150     <- Mouse: botón, X, Y, delay
K|Down|A|50            <- Tecla: estado, tecla, delay
K|Up|A|100
```

### 🚀 Uso rápido

1. Ejecuta `repetidor.ahk`
2. Presiona **`Ctrl + Alt + R`** para comenzar a grabar
3. Realiza las acciones que deseas automatizar
4. Presiona **`Ctrl + Alt + R`** nuevamente para detener
5. Usa **`Ctrl + Alt + T`** para reproducir o **`Ctrl + Alt + A`** para cargar otra macro

### 🛠️ Desarrollo

El script utiliza:
- **InputHook** para capturar teclado sin bloquear
- **Hotkeys** para capturar eventos de mouse
- **Clases** para encapsular la lógica del grabador
- **Map** para almacenar acciones con sus propiedades

---

<div align="center">

**Hecho con ❤️ para la comunidad de AutoHotkey**

</div>
