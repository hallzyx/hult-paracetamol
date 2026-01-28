# 🚀 INICIO RÁPIDO - Medicamentos Genéricos App

## ⚡ Ejecutar en 1 minuto

### Opción 1: Chrome (Web) - RECOMENDADO PARA PROTOTIPADO

```bash
cd c:\Users\halli\OneDrive\Documentos\shuffles\hult
flutter run -d chrome
```

✅ Se abre automáticamente en navegador  
✅ Hot reload (edita código y se recarga al instante)  
✅ Developer tools del navegador disponibles  
✅ Compatible con responsive design (probar en móvil)

### Opción 2: Windows (Desktop)

```bash
cd c:\Users\halli\OneDrive\Documentos\shuffles\hult
flutter run -d windows
```

✅ Aplicación nativa de Windows  
✅ Performance optimizado  
✅ Funciona sin navegador

---

## 📊 Documentos del Proyecto

| Archivo | Contenido | Para Quién |
|---------|-----------|-----------|
| [context.md](context.md) | Crisis de medicamentos, regulación | Product, Strategy |
| [features.md](features.md) | 10 features principales | Developers, PM |
| [insights.md](insights.md) | Preguntas especialista médico | Doctors, Domain experts |
| [userflows.md](userflows.md) | 3 flows con diagramas + specs UX | Designers, Developers |
| [ux-analysis.md](ux-analysis.md) | Análisis y mejoras UX/UI | Designers, QA |

---

## 🎨 Estructura de Proyecto (por crear)

```
lib/
├── main.dart
├── screens/
│   ├── scanner_screen.dart          # Flow 1: Escaneo de receta
│   ├── medicine_search_screen.dart  # Flow 1: Búsqueda de genéricos
│   ├── pharmacy_finder_screen.dart  # Flow 2: Búsqueda de farmacias
│   └── validation_screen.dart       # Flow 3: Validación post-compra
├── widgets/
│   ├── bioequivalence_semaphore.dart
│   ├── pharmacy_card.dart
│   └── loading_skeleton.dart
├── models/
│   ├── medicine.dart
│   ├── pharmacy.dart
│   └── user.dart
└── providers/
    └── app_providers.dart           # State management (Riverpod)
```

---

## 🛠️ Próximos Pasos

### 1️⃣ Crear estructura base
```bash
flutter create . --platforms=windows,web  # ✅ Ya hecho
```

### 2️⃣ Agregar dependencias
```bash
flutter pub add riverpod flutter_riverpod  # State management
flutter pub add google_ml_kit               # OCR
flutter pub add geolocator                 # GPS
flutter pub add sqflite                    # Base de datos local
```

### 3️⃣ Implementar Screen 1 (Escaneo)
- [ ] Crear scanner_screen.dart
- [ ] Implementar OCR con google_ml_kit
- [ ] Crear widget de semáforo (verde/amarillo/rojo)
- [ ] Conectar con datos de medicamentos

### 4️⃣ Testing
```bash
flutter test                    # Unit tests
flutter drive -d chrome         # Integration tests
```

---

## 💡 Tips de Desarrollo

### Editar UI en tiempo real (Hot Reload)
1. Ejecutar `flutter run -d chrome`
2. Editar archivo Dart
3. Presionar `r` en terminal
4. La app se recarga automáticamente

### Debuggear en Chrome
1. Abrir Chrome DevTools (F12)
2. Ir a "Sources" para ver el código Dart
3. Poner breakpoints y debuggear

### Responsive Design (móvil en Chrome)
1. F12 → Device Toggle (Ctrl+Shift+M)
2. Seleccionar dispositivo (Pixel 5, iPhone 12, etc)
3. Ver cómo se ve en móvil

---

## 🎯 Current Status

✅ **Documentación completa**
- Contexto del problema
- Features definidas
- User flows con UX analysis
- Design system especificado
- Especificaciones de accesibilidad

⏳ **Desarrollo**
- Flutter setup: ✅ COMPLETADO
- Estructura de carpetas: ⏳ Por crear
- Screens principales: ⏳ Por implementar
- Testing: ⏳ Por implementar

---

## 📱 Resultado Esperado

Cuando ejecutes `flutter run -d chrome`, deberías ver:

1. **Splash Screen** con logo
2. **Pantalla de Bienvenida** con onboarding
3. **Botón "Escanear Receta"**
4. ... (más pantallas conforme avances)

---

## 🆘 Errores Comunes

### Error: "Chrome not found"
```bash
flutter config --enable-web
flutter run -d chrome
```

### Error: "No devices found"
```bash
flutter devices  # Ver dispositivos disponibles
```

### Error: "Package not found"
```bash
flutter pub get
```

---

## 📞 Contacto Rápido

**Última actualización**: 28 de enero de 2026  
**Proyecto**: Hult Prize On-Campus  
**Equipo**: Medicamentos Genéricos Perú
