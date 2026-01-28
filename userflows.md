# User Flows Core - Medicamentos Genéricos

## 📋 Descripción General

Estos 3 user flows representan los flujos críticos que abordan directamente los problemas identificados en el contexto del proyecto y los insights del especialista.

---

## 🔍 User Flow 1: Escaneo de Receta y Búsqueda de Genérico Bioequivalente

**Objetivo**: Transformar una receta de medicamento de marca en una opción genérica bioequivalente validada científicamente.

**Usuario**: Paciente con receta médica buscando ahorrar sin sacrificar calidad

**Problema que resuelve**: 
- Desconfianza en genéricos (64.7% de la población)
- Falta de información sobre bioequivalencia
- Solo 5% de genéricos tienen bioequivalencia demostrada

```mermaid
flowchart TD
    Start([Usuario abre app]) --> Camera[Seleccionar 'Escanear Receta']
    Camera --> Scan[Capturar foto de receta]
    Scan --> LoadingState[⏳ Loading: Skeleton + Progress]
    LoadingState --> LoadingText["Analizando receta... 60%"]
    LoadingText --> OCR{OCR procesa imagen}
    
    OCR -->|Error lectura| ErrorMsg[❌ Error inline con mensaje claro]
    ErrorMsg --> Retry[Opciones: Manual o Reintentar]
    Retry --> Manual[Ingresar manualmente con tooltip]
    Retry --> Rescan[Tomar nueva foto]
    Rescan --> Scan
    
    OCR -->|Éxito| Extract[Extraer DCI + Dosis]
    Manual --> Extract
    Extract --> Validate{¿DCI en listado 434?}
    
    Validate -->|No| NotCovered[Mostrar: No es genérico obligatorio]
    NotCovered --> SearchBrand[Buscar precio de marca]
    SearchBrand --> ShowBrandOnly[Mostrar solo opciones de marca]
    
    Validate -->|Sí| SearchGen[⏳ Buscar genéricos equivalentes]
    SearchGen --> CheckBio{¿Tiene bioequivalencia certificada?}
    
    CheckBio -->|Sin certificar| YellowFlag[🟡 AMARILLO: Genérico legal sin bioequivalencia]
    CheckBio -->|Certificado| GreenFlag[🟢 VERDE: Bioequivalente certificado DIGEMID]
    CheckBio -->|No intercambiable| RedFlag[🔴 ROJO: No es genérico intercambiable]
    
    YellowFlag --> ShowYellowInfo["ℹ️ Tooltip: Genérico legal pero sin estudios"]
    ShowYellowInfo --> ShowGenOptions
    
    GreenFlag --> ShowCert[Mostrar certificación DIGEMID]
    ShowCert --> ShowGenOptions
    
    RedFlag --> ShowRedInfo["⚠️ No recomendado como alternativa"]
    ShowRedInfo --> ShowBrandOnly
    
    ShowGenOptions[Card compacto con accordion] --> CompareCard["💊 LOSARTÁN 50mg<br/>🟢 Bioequivalente<br/>Marca: S/85 | Genérico: S/12.50<br/>✨ Ahorras 85%<br/>▼ Ver certificación"]
    CompareCard --> Decision{Usuario decide}
    
    Decision -->|Elegir genérico| Flow2[Continuar a Flow 2: Verificar Stock]
    Decision -->|Elegir marca| SearchPharmacy[Buscar farmacias con marca]
    
    ShowBrandOnly --> SearchPharmacy
    SearchPharmacy --> End([Fin])
    Flow2 --> End
    
    style GreenFlag fill:#90EE90
    style YellowFlag fill:#FFD700
    style RedFlag fill:#FFCDD2
    style LoadingState fill:#E3F2FD
    style ErrorMsg fill:#FFEBEE
    style CompareCard fill:#F1F8E9
```

**KPIs del Flow**:
- Tasa de éxito del OCR en extracción de DCI
- % de medicamentos con bioequivalencia certificada encontrados
- Tasa de conversión: Marca → Genérico
- Tiempo promedio de escaneo a decisión
- Tiempo de loading promedio (meta: <3 segundos)
- % de usuarios que leen tooltips educacionales

**Mejoras UX Aplicadas** (basado en ux-analysis.md):
- ✅ **Loading states críticos**: Skeleton screen + progress bar durante OCR
- ✅ **Semáforo con 3 estados**: Verde (certificado), Amarillo (sin certificar), Rojo (no intercambiable)
- ✅ **Tooltips educacionales**: Explican DCI y bioequivalencia en primer uso
- ✅ **Accordion en lugar de navegación**: Reduce fricción de decisiones
- ✅ **Error feedback inline**: Mensajes de error cerca del problema

**Especificaciones de Accesibilidad**:
- Touch targets: Mínimo 44x44px (48px en móvil)
- Contraste de colores: 4.5:1 mínimo (WCAG AA)
- Screen readers: Aria-labels en botones, alt-text en imágenes
- Font size: Mínimo 16px en móvil
- Focus states: Outline visible para navegación por teclado

---

## 🏥 User Flow 2: Verificación de Cobertura de Seguro y Stock en Farmacia

**Objetivo**: Asegurar que el medicamento elegido esté cubierto por el seguro del usuario y disponible en farmacias cercanas.

**Usuario**: Paciente con EPS/SIS que necesita confirmar cobertura y disponibilidad

**Problema que resuelve**:
- Petitorios de seguros rechazan medicamentos no listados
- 85% de hospitales desabastecidos
- Farmacias dicen "no hay" cuando deberían tener stock

```mermaid
flowchart TD
    Start([Usuario seleccionó medicamento]) --> InsuranceCard["📋 Card de Cobertura Unificado"]
    
    InsuranceCard --> HasInsurance{¿Tiene seguro?}
    HasInsurance -->|No| SkipInsurance[Sin validación de seguro]
    SkipInsurance --> StockCheck
    
    HasInsurance -->|Sí| UnifiedValidation["⏳ Validando cobertura..."]
    UnifiedValidation --> CheckCoverage{¿Cubierto?}
    
    CheckCoverage -->|✅ Sí| ShowCoverageCard["📋 Card Compacto:<br/>✅ LOSARTÁN cubierto<br/>Precio: S/12.50<br/>Tu copago: S/2.50 (20%)<br/>Seguro cubre: S/10.00<br/>💰 Ahorras S/82.50 vs marca"]
    ShowCoverageCard --> StockCheck
    
    CheckCoverage -->|❌ No| NotCovered["❌ No cubierto por tu seguro"]
    NotCovered --> ShowAlternatives{¿Alternativas?}
    
    ShowAlternatives -->|Sí| InlineAlternatives["📋 Alternativas cubiertas:<br/>▪️ Opción A: S/15 (copago S/3)<br/>▪️ Opción B: S/18 (copago S/3.60)"]
    InlineAlternatives --> QuickSelect[Tap para seleccionar]
    QuickSelect --> StockCheck
    
    ShowAlternatives -->|No| PayFullCard["💰 Pagarás 100% de bolsillo: S/12.50<br/>¿Continuar?"]
    PayFullCard --> ContinueAnyway{Continuar}
    ContinueAnyway -->|No| End([Fin])
    ContinueAnyway -->|Sí| StockCheck
    
    StockCheck["⏳ Verificar stock (skeleton screen)"]
    Note1["NOTA: Ubicación pedida en onboarding inicial,<br/>no aquí para evitar fricción"] -.-> StockCheck
    
    StockCheck --> SearchNearby[Buscar farmacias en 5km con ubicación ya autorizada]
    SearchNearby --> QueryStock["⏳ Consultando stock en tiempo real..."]
    QueryStock --> HasStock{¿Stock disponible?}
    
    HasStock -->|No| Expand["⏳ Expandiendo búsqueda a 10km..."]
    Expand --> SearchAgain[Buscar nuevamente]
    SearchAgain --> HasStockExpanded{¿Encontrado?}
    
    HasStockExpanded -->|No| NoStock["❌ Sin stock cercano"]
    NoStock --> QuickActions["🔔 Notificarme | 🚚 Ver delivery online"]
    QuickActions --> DeliveryOption
    
    HasStockExpanded -->|Sí| ShowResults
    HasStock -->|Sí| ShowResults["✅ Mostrar farmacias con stock"]
    
    ShowResults --> QuickFilters["Filtros rápidos (chips): 💰Precio | 📍Distancia | ⭐Rating"]
    QuickFilters --> DisplayList
    
    DisplayList["Lista de Cards Compactos"] --> PharmacyCard["📍 InkaFarma<br/>S/12.50 • 2.3km • ⭐4.8<br/>✅ Stock verificado hace 2h<br/>📊 95% confiabilidad<br/>[📞] [🚗] [📦Reservar]"]
    PharmacyCard --> QuickActionButtons{Acción}
    
    QuickActionButtons -->|📞| CallPhone[Llamar directamente]
    QuickActionButtons -->|🚗| GPS[Navegación GPS]
    QuickActionButtons -->|📦| Reserve[Reservar con 1 tap]
    QuickActionButtons -->|🚚| Delivery[Pedir delivery]
    
    GPS --> End
    Reserve --> Flow3[Continuar a Flow 3]
    Delivery --> Flow3
    DeliveryOption --> Flow3
    CallPhone --> End
    
    End([Fin])
    
    style NotCovered fill:#FFEBEE
    style ShowCoverageCard fill:#E8F5E9
    style NoStock fill:#FFF3E0
    style ShowResults fill:#E3F2FD
    style QuickFilters fill:#FFF9C4
```

**KPIs del Flow**:
- % de medicamentos cubiertos por seguros
- Tasa de aceptación de alternativas cubiertas
- % de búsquedas con stock disponible
- Radio promedio de búsqueda necesario
- Tasa de conversión a reserva/delivery
- Tiempo de carga de stock (meta: <2 segundos)
- % de usuarios que usan quick actions (llamar/GPS)

**Mejoras UX Aplicadas** (basado en ux-analysis.md):
- ✅ **Validación de seguro compactada**: Todo en un card unificado vs. múltiples pantallas
- ✅ **Ubicación en onboarding**: Ya no se pide en medio del flow (reducir fricción)
- ✅ **Skeleton screens**: Durante búsqueda de stock
- ✅ **Quick actions en lista**: Botones directos [📞] [🚗] [📦] sin entrar al detalle
- ✅ **Transparencia de stock**: Timestamp "verificado hace 2h" + confiabilidad 95%
- ✅ **Filtros con chips**: Rápidos y touch-friendly (44x44px mínimo)

**Especificaciones de Accesibilidad**:
- Cards de farmacia con contraste adecuado (4.5:1)
- Botones de acción rápida: 48x48px en móvil
- Aria-labels: "Llamar a InkaFarma", "Navegar a farmacia"
- Prefers-reduced-motion: Sin animaciones complejas
- Responsive: Breakpoints 375px, 768px, 1024px

**Onboarding Optimizado** (ejecutado antes de este flow):
```
Pantalla 1: Bienvenida
Pantalla 2: "📍 Encontrar farmacias cerca" → Explicar beneficio ANTES de pedir ubicación
Pantalla 3: "🔔 Avisarte cuando haya stock" → Explicar beneficio de notificaciones
Pantalla 4: ¡Listo para buscar!
```

---

## 🛒 User Flow 3: Compra/Reserva y Validación Post-Compra

**Objetivo**: Facilitar la adquisición del medicamento y validar que la farmacia cumplió con la disponibilidad reportada.

**Usuario**: Paciente listo para adquirir el medicamento y verificar cumplimiento

**Problema que resuelve**:
- Farmacias incumplen ley diciendo "no hay"
- Falta de accountability en el sistema
- Necesidad de datos para mejorar el sistema

```mermaid
flowchart TD
    Start([Usuario seleccionó farmacia]) --> Method{Método de adquisición}
    
    Method -->|Delivery| DeliveryFlow[Flujo de delivery]
    Method -->|Reserva| ReserveFlow[Flujo de reserva]
    Method -->|Ir directamente| DirectFlow[Flujo directo]
    
    %% DELIVERY FLOW
    DeliveryFlow --> CheckDelivery{¿Farmacia ofrece delivery?}
    CheckDelivery -->|No| ThirdParty[Mostrar opciones delivery terceros]
    ThirdParty --> SelectDelivery[Rappi, etc.]
    SelectDelivery --> ConfirmOrder
    
    CheckDelivery -->|Sí| NativeDelivery[Delivery nativo farmacia]
    NativeDelivery --> AddToCart[Agregar al carrito]
    AddToCart --> ReviewOrder[Revisar orden]
    ReviewOrder --> PaymentMethod{Método de pago}
    
    PaymentMethod --> Card[Tarjeta]
    PaymentMethod --> Cash[Efectivo contra entrega]
    PaymentMethod --> Insurance[Cargo a seguro]
    
    Card --> ProcessPayment[Procesar pago]
    Cash --> ConfirmOrder
    Insurance --> ValidateInsurance[Validar cobertura]
    ValidateInsurance --> ConfirmOrder
    ProcessPayment --> ConfirmOrder
    
    ConfirmOrder[Confirmar orden] --> WaitDelivery[Esperar entrega]
    WaitDelivery --> Track[Tracking en tiempo real]
    Track --> Delivered{¿Entregado?}
    
    Delivered -->|No| ContactSupport[Contactar soporte]
    Delivered -->|Sí| Validate
    
    %% RESERVE FLOW
    ReserveFlow --> EnterData[Ingresar datos contacto]
    EnterData --> SelectTime[Seleccionar hora de retiro]
    SelectTime --> ConfirmReserve[Confirmar reserva]
    ConfirmReserve --> Notification[Recibir código de reserva]
    Notification --> Reminder[Recordatorio antes de expirar]
    Reminder --> GoToPharmacy[Ir a farmacia]
    GoToPharmacy --> Validate
    
    %% DIRECT FLOW
    DirectFlow --> ShowAddress[Mostrar dirección y horario]
    ShowAddress --> GPSNav[Navegación GPS]
    GPSNav --> Arrived[Llegar a farmacia]
    Arrived --> Validate
    
    %% VALIDATION FLOW SIMPLIFICADO
    Validate["📝 Validación Post-Compra"] --> QuickValidation["¿Encontraste el medicamento?<br/>[✅ Sí, todo bien] [❌ Tuve problemas]"]
    
    QuickValidation -->|✅ Sí| SimpleRating["🎉 ¡Genial!<br/>⭐⭐⭐⭐⭐<br/>¿Cómo estuvo?<br/>[Opcional: comentario]"]
    SimpleRating --> RatePharmacy[Enviar calificación]
    RatePharmacy --> Gamification["✨ +10 puntos<br/>🛡️ Badge Verificador<br/>Tu impacto: 156 personas verán tu reporte<br/>Progreso: 40/100 pts"]
    Gamification --> AddBadge[Farmacia gana puntos]
    
    QuickValidation -->|❌ Problemas| QuickReport["¿Qué pasó?<br/>☐ No tenían medicamento<br/>☐ Precio diferente<br/>☐ Medicamento incorrecto<br/>☐ Otro<br/>[📷 Foto opcional]"]
    QuickReport --> OneClickReport["[Reportar problema] (1 tap)"]
    
    OneClickReport --> CheckSeverity{Gravedad}
    CheckSeverity -->|Crítico| Serious["⚠️ Medicamento incorrecto"]
    CheckSeverity -->|Alto| Violation["❌ No tenían stock (violación RM 220-2024)"]
    CheckSeverity -->|Medio| PriceIssue["💰 Precio diferente"]
    
    Serious --> NotifyAuthority[Notificar a DIGEMID automáticamente]
    NotifyAuthority --> RateLow[Calificar 1⭐]
    
    Violation --> IncidentReport[Crear reporte + reducir ranking]
    IncidentReport --> AlertDIGEMID[Alertar DIGEMID si recurrente]
    AlertDIGEMID --> RateLow
    
    PriceIssue --> UpdateDB[Actualizar BD de precios]
    UpdateDB --> RateMedium[Calificar 2-3⭐]
    
    Verify -->|No| NoObligation[No era obligatorio]
    NoObligation --> UpdateStock[Actualizar info de stock]
    UpdateStock --> SuggestAlternative[Sugerir farmacia alternativa]
    
    %% FEEDBACK LOOP
    AddBadge --> DataAnalytics
    RateMedium --> DataAnalytics
    RateLow --> DataAnalytics
    AlertDIGEMID --> DataAnalytics
    SuggestAlternative --> DataAnalytics
    
    DataAnalytics[Analítica de datos] --> Insights[Generar insights]
    Insights --> PredictiveModel[Alimentar modelo predictivo]
    PredictiveModel --> ImproveSystem[Mejorar recomendaciones]
    ImproveSystem --> ThankUser[Agradecer al usuario]
    
    ThankUser --> Complete{¿Tratamiento continuo?}
    Complete -->|Sí| Reminder2[Configurar recordatorios]
    Complete -->|No| End
    
    Reminder2 --> Schedule[Agendar próxima compra]
    Schedule --> End([Fin])
    
    ContactSupport --> End
    
    style GoodExperience fill:#C8E6C9
    style Violation fill:#FFCDD2
    style ReportViolation fill:#FF8A80
    style AddBadge fill:#81C784
    style DataAnalytics fill:#90CAF9
```

**KPIs del Flow**:
- Tasa de éxito de delivery/reserva
- % de farmacias que realmente tenían stock reportado
- Número de violaciones reportadas de RM 220-2024
- Rating promedio de farmacias
- % de usuarios que configuran recordatorios de tratamiento
- Datos de demanda insatisfecha capturados
- Tasa de participación en validación (meta: >60%)
- Tiempo promedio de validación (meta: <30 segundos)
- % de usuarios que ganan badges/puntos

**Mejoras UX Aplicadas** (basado en ux-analysis.md):
- ✅ **Validación en 2 pasos**: Quick validation (5 seg) vs. validación compleja anterior
- ✅ **Gamificación integrada**: Sistema de puntos + badges + impacto visible
- ✅ **Reporte de 1 tap**: Checkboxes simples + foto opcional
- ✅ **Tracking con contexto**: Nombre de repartidor, tiempo estimado, estado claro
- ✅ **Feedback immediate**: Usuario ve impacto inmediato de su reporte

**Sistema de Gamificación**:
- 10 puntos por validación simple
- 25 puntos por reporte con evidencia
- 50 puntos por detectar violación de ley
- Badges desbloqueables:
  - 🛡️ Verificador (primera validación)
  - 🏆 Experto (100 puntos)
  - 👑 Defensor de la Comunidad (500 puntos)
- Beneficios: Alertas prioritarias, descuentos delivery, beta features

**Especificaciones de Accesibilidad**:
- Botones de validación: 48x48px mínimo
- Contraste de badges/puntos: 4.5:1
- Haptic feedback en gamificación (vibración sutil)
- Voice-over: "Has ganado 10 puntos de comunidad"
- Prefers-reduced-motion: Sin confetti animado excesivo

---

## 📊 Métricas Transversales

### Métricas de Impacto General
- **Ahorro total generado** (agregado de todos los usuarios)
- **Tasa de confianza en genéricos** (pre vs post uso de app)
- **Adherencia al tratamiento** (% usuarios que completan tratamientos)

### Métricas de Calidad de Datos
- **Precisión del OCR** (% de DCI correctamente identificados)
- **Cobertura de bioequivalencia** (% de medicamentos con certificación)
- **Actualidad de stock** (tiempo entre reporte y validación)

### Métricas de Negocio (B2B)
- **Ahorro generado para aseguradoras** (copagos evitados)
- **Violaciones detectadas** (para DIGEMID)
- **Demanda insatisfecha identificada** (para farmacias)

---

## 🎯 Puntos Críticos de Cada Flow

### Flow 1: Escaneo y Bioequivalencia
- **Crítico**: Precisión del OCR en DCI
- **Crítico**: Base de datos de bioequivalencia actualizada
- **Crítico**: UX del semáforo de confianza debe ser claro
- **Bloqueante**: Si no hay bioequivalencia certificada, perder confianza

### Flow 2: Cobertura y Stock
- **Crítico**: Integración con petitorios de EPS
- **Crítico**: Stock en tiempo real confiable
- **Crítico**: Cálculo preciso de copago
- **Bloqueante**: Si no hay stock, frustración del usuario

### Flow 3: Compra y Validación
- **Crítico**: Sistema de reportes debe ser simple
- **Crítico**: Validación post-compra genera datos valiosos
- **Crítico**: Accountability de farmacias mejora el sistema
- **Bloqueante**: Si farmacias sistemáticamente no tienen stock, el app pierde valor

---

## 🔄 Ciclo de Mejora Continua

Los 3 flows se retroalimentan:

1. **Flow 1** identifica demanda de genéricos bioequivalentes
2. **Flow 2** valida disponibilidad real vs reportada
3. **Flow 3** genera datos de cumplimiento y experiencia real
4. Los datos del **Flow 3** mejoran la precisión del **Flow 2**
5. Los insights mejoran las recomendaciones del **Flow 1**

---

## 📱 Especificaciones Técnicas de Implementación

### Design System (Healthcare Trust)

**Paleta de Colores**:
```css
--primary: #0066CC;         /* Azul médico (confianza) */
--primary-light: #E6F2FF;
--success: #00AA66;          /* Verde salud (bioequivalencia) */
--warning: #FFB800;          /* Amarillo (precaución) */
--error: #DC3545;            /* Rojo (problemas) */
--text-primary: #0F172A;     /* Slate-900 */
--text-secondary: #475569;   /* Slate-600 */
--background: #F8FAFC;
--surface: #FFFFFF;
--border: #E2E8F0;
```

**Tipografía**:
- Heading: Inter Bold
- Body: Inter Regular (16px mínimo en móvil)
- Line-height: 1.6 (1.5-1.75 para legibilidad)
- Monospace: JetBrains Mono (códigos/números)

**Componentes Responsive**:
- Touch targets: 44x44px desktop, 48x48px móvil
- Breakpoints: 375px, 768px, 1024px, 1440px
- Z-index scale: 10 (cards), 20 (dropdowns), 30 (modals), 50 (toasts)

### Accesibilidad (WCAG AA)

**Contraste de Colores**:
- Texto normal: 4.5:1 mínimo
- Texto grande (18px+): 3:1 mínimo
- Iconos interactivos: 3:1 mínimo

**Navegación**:
- Tab order lógico (matches visual order)
- Focus states visibles (2px outline #0066CC)
- Skip links para navegación rápida
- Aria-labels en botones icon-only

**Multilingüe**:
- Español (default)
- Quechua
- Aymara
- Voice-over support para todos los idiomas

### Performance

**Loading States**:
- Skeleton screens: <150ms para aparecer
- Progress indicators: Para operaciones >1 segundo
- Prefers-reduced-motion: Respetado en animaciones

**Optimización**:
- Lazy loading para listas largas (farmacias)
- Image optimization: WebP + srcset
- Caching: Medicamentos + stock en local storage
- Offline-first: Service workers para funcionalidad sin internet

### Animaciones

**Micro-interactions**:
- Duration: 150-300ms
- Easing: ease-out para entradas, ease-in para salidas
- Properties: transform/opacity (mejor performance que width/height)

**Transiciones entre screens**:
- Fade: 200ms
- Slide: 300ms con ease-out
- Scale: Evitar (causa layout shift)

---

**Fecha de creación**: 28 de enero de 2026  
**Última actualización**: 28 de enero de 2026  
**Basado en**: context.md, features.md, insights.md, ux-analysis.md  
**Mejoras aplicadas**: Loading states, semáforo 3 estados, validación simplificada, gamificación, onboarding optimizado, quick actions  
**Estado**: Refinado con mejores prácticas UX - Listo para prototipado  
**Próximo paso**: Crear prototipos de alta fidelidad en Figma
