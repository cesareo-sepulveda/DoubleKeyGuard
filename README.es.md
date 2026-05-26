# DoubleKeyGuard

DoubleKeyGuard es una utilidad ligera para macOS que vive en la barra de menús y reduce pulsaciones duplicadas accidentales causadas por rebote del teclado.

Escucha eventos globales `keyDown`, compara el código físico de la tecla junto con modificadores relevantes y bloquea una segunda pulsación cuando ocurre demasiado rápido. El umbral por defecto es `65 ms` y puede ajustarse entre `20 ms` y `300 ms`.

## Estado actual de distribucion

DoubleKeyGuard es por ahora una version experimental temprana.

- El codigo fuente tiene licencia MIT.
- Las builds publicas no estan firmadas ni notarizadas por Apple.
- macOS puede mostrar advertencias de seguridad al abrir una build descargada.
- La ruta mas segura es revisar el codigo y compilarlo localmente con Xcode.

Las instrucciones para la build sin firmar estan en [INSTALL_UNSIGNED.es.md](INSTALL_UNSIGNED.es.md).

## Privacidad

DoubleKeyGuard está diseñado para funcionar solo en local.

- No almacena texto escrito.
- No registra texto escrito.
- No sube datos del teclado.
- No incluye analítica ni telemetría.
- No usa red.

La lógica de debounce solo usa tiempo entre eventos, código físico de tecla, modificadores seleccionados y el campo de autorepetición.

## Por qué necesita Accesibilidad

La app usa un event tap de CoreGraphics para filtrar eventos `keyDown` duplicados a nivel del sistema. macOS exige permiso de Accesibilidad para eso y, según la versión, también puede pedir Input Monitoring.

Si la app deja de filtrar después de moverla a `/Applications`, vuelve a habilitarla en:

- `System Settings -> Privacy & Security -> Accessibility`
- `System Settings -> Privacy & Security -> Input Monitoring`

Para desarrollo local, App Sandbox debe estar desactivado salvo que implementes una estrategia de entitlements compatible.

## Compilación

Abre `DoubleKeyGuard.xcodeproj` en Xcode 15 o superior y ejecuta el scheme `DoubleKeyGuard`.

También puedes compilar por terminal:

```bash
xcodebuild \
  -project DoubleKeyGuard.xcodeproj \
  -scheme DoubleKeyGuard \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Uso

Al iniciar, la app corre como utilidad de barra de menús y no abre una ventana principal por defecto.

La app solo filtra teclas cuando el estado dice `Active`. Si dice que falta permiso de Accessibility, activa DoubleKeyGuard en `System Settings -> Privacy & Security -> Accessibility` y reinicia el filtro.

Acciones disponibles:

- Activar o desactivar el filtro
- Ver el umbral actual
- Subir el umbral `5 ms`
- Bajar el umbral `5 ms`
- Abrir la ventana de configuración
- Abrir ajustes de privacidad
- Reiniciar el filtro
- Salir

Rango recomendado:

- `45-80 ms` para la mayoría de casos
- Empieza en `65 ms` y ajusta según tu teclado
- Prueba valores más altos solo si los duplicados continúan

## Licencia

MIT. Ver [LICENSE](LICENSE).
