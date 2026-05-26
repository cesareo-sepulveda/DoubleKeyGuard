# Instalar la version sin firmar

DoubleKeyGuard se distribuye por ahora como codigo fuente y como build experimental sin firma oficial.

"Sin firmar" significa que la app no esta firmada con Apple Developer ID y no esta notarizada por Apple. macOS puede mostrar una advertencia indicando que no puede verificar al desarrollador. Eso es esperado en esta build experimental.

## Opcion mas segura

Si tienes Xcode, compila la app desde el codigo fuente:

```bash
xcodebuild \
  -project DoubleKeyGuard.xcodeproj \
  -scheme DoubleKeyGuard \
  -configuration Debug \
  -destination 'platform=macOS' \
  build
```

## Instalar la app descargada

1. Descarga el zip del release.
2. Descomprimelo.
3. Mueve `DoubleKeyGuard.app` a `/Applications`.
4. Haz clic derecho en `DoubleKeyGuard.app` y elige `Open`.
5. Confirma la advertencia de seguridad de macOS.
6. Abre `System Settings -> Privacy & Security -> Accessibility`.
7. Agrega y activa `/Applications/DoubleKeyGuard.app`.
8. Abre DoubleKeyGuard y confirma que diga `Active`.

Si macOS sigue diciendo que falta permiso de Accessibility, elimina DoubleKeyGuard de la lista de Accessibility, agrega otra vez `/Applications/DoubleKeyGuard.app` y reinicia la app.

## Quitar cuarentena opcionalmente

Algunas configuraciones de macOS pueden seguir bloqueando una app descargada sin firma oficial. Usuarios avanzados pueden quitar el atributo de cuarentena:

```bash
xattr -dr com.apple.quarantine /Applications/DoubleKeyGuard.app
```

Solo ejecutes esto con software en el que confias. La ruta preferida es revisar el codigo y compilarlo tu mismo.

## Recordatorio de privacidad

DoubleKeyGuard no guarda texto escrito, no registra texto escrito, no sube datos del teclado, no usa analitica y no usa red.
