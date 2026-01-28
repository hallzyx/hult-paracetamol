# Insights del Especialista - Preguntas Clave

## 📋 Fuente
Consultas realizadas a especialista médico sobre medicamentos genéricos y el sistema de salud peruano.

---

## ❓ Preguntas y Respuestas del Especialista

### 1. ¿Puede la medicina genérica reemplazar realmente a la de marca?

**Respuesta del Especialista:**

**Legalmente**: Sí

**Clínicamente**: Depende

**Explicación detallada:**
- El médico confía en la marca por la **garantía de calidad de los insumos** y los estudios originales
- Para que un reemplazo sea confiable, el genérico debe ser **intercambiable (bioequivalente)**
- Debe asegurar que tenga el **mismo efecto en el mismo tiempo** que la marca

**Implicación para el producto:**
- La validación de bioequivalencia debe ser el pilar central del sistema
- Necesitamos mostrar certificaciones y estudios que respalden la intercambiabilidad
- La confianza se construye con información científica, no solo con precio

---

### 2. ¿Qué es lo más importante que debe leer nuestro sistema (IA/OCR) en una receta para que sea válido?

**Respuesta del Especialista:**

**El Principio Activo (DCI)** - Es el dato innegociable.

**Explicación detallada:**
- Por ley, todo médico debe prescribir el nombre genérico
- Si la app identifica correctamente la **molécula y la dosis**, la sugerencia de ahorro tiene base legal

**Implicación para el producto:**
- El OCR debe estar optimizado para extraer la DCI con alta precisión
- Priorizar la identificación de:
  1. Principio Activo (DCI)
  2. Dosis/Concentración
  3. Forma farmacéutica
- Validar contra el listado oficial de 434 medicamentos genéricos
- La precisión en este punto determina la legalidad de todas las sugerencias

---

### 3. ¿Por qué alguien que paga un seguro privado usaría genéricos?

**Respuesta del Especialista:**

**"Es el punto más difícil"**

**Barrera Identificada:**
- El usuario de EPS asocia "genérico" con el sistema público (MINSA)
- Siente que, al pagar un seguro caro, **merece "lo mejor"** (la marca)
- Existe una **barrera de estatus y desconfianza**

**Solución propuesta por el especialista:**
- La app debe romper esta barrera con **información científica**
- No se trata de "ahorrar porque eres pobre", sino de "ser inteligente con tu dinero"

**Implicación para el producto:**
- El UX debe evitar connotaciones de "alternativa económica de baja calidad"
- Posicionar los genéricos como **decisión inteligente respaldada por ciencia**
- Mostrar que médicos y profesionales de salud también eligen genéricos
- Destacar ahorro como "optimización" no como "necesidad"
- Incluir testimonios de usuarios de seguros privados que usan genéricos

---

### 4. ¿Cómo ganan las aseguradoras o cómo influyen en la compra?

**Respuesta del Especialista:**

**Sistema de Petitorios:**
- Las aseguradoras se rigen por un **Petitorio** (lista aprobada de medicamentos)
- Si el médico receta algo que **no está en esa lista aprobada**, el seguro **rechaza la cobertura**
- Consecuencia: **El paciente paga todo de su bolsillo**

**Oportunidad para el producto:**
- La app sería **muy útil** si ayuda al usuario a encontrar medicamentos que **sí estén cubiertos por su plan específico**

**Implicación para el producto:**
- Integración con petitorios de cada EPS es CRÍTICA
- Base de datos actualizada de cobertura por aseguradora
- Filtro que muestre solo medicamentos cubiertos por el plan del usuario
- Alertas cuando un medicamento NO está cubierto
- Sugerencias de alternativas cubiertas por el seguro
- Cálculo de copago preciso según plan

---

### 5. ¿La ley de genéricos actual es suficiente para el paciente?

**Respuesta del Especialista:**

**Problema identificado:**
- Aunque la ley **obliga a las farmacias a tener stock** de genéricos
- **En la práctica**, el paciente llega y le dicen que **"no hay"**
- Resultado: Paciente **forzado a comprar la marca**

**Solución propuesta:**
- Una app que **transparente el stock real** y los **precios de los genéricos bioequivalentes**
- Esto **empodera al paciente** frente a la farmacia

**Implicación para el producto:**
- El feature de "stock en tiempo real" es ESENCIAL
- Sistema de reporte de usuarios cuando una farmacia dice "no hay" pero debería tener
- Verificación de cumplimiento de la RM 220-2024 (30% de genéricos obligatorios)
- Ranking de farmacias basado en disponibilidad real vs. reportada
- Posibilidad de denunciar incumplimiento ante DIGEMID
- Gamificación: farmacias ganan badges por cumplimiento verificado

---

## 💡 Insights Clave para el Desarrollo del Producto

### Insight #1: La confianza es ciencia, no precio
- El precio bajo NO vende si no hay respaldo científico
- Cada sugerencia debe venir con certificación de bioequivalencia
- La transparencia científica rompe barreras culturales

### Insight #2: El DCI es el corazón del sistema
- Sin identificación precisa del Principio Activo, no hay base legal
- El OCR debe tener precisión de nivel farmacéutico
- Dosis y forma farmacéutica son igualmente críticos

### Insight #3: Los seguros privados son el mercado difícil pero rentable
- Barrera psicológica de estatus
- Necesitan posicionamiento como "decisión inteligente"
- El ahorro debe ser secundario a la validación científica

### Insight #4: Los petitorios son el filtro invisible
- Muchos pacientes no saben que su seguro rechazará ciertos medicamentos
- La app puede prevenir sorpresas desagradables en farmacia
- B2B con aseguradoras: les ahorramos dinero al dirigir hacia genéricos cubiertos

### Insight #5: "No hay" es el fraude invisible
- Farmacias incumplen la ley sistemáticamente
- El stock transparente es una herramienta de accountability
- El usuario necesita poder verificar antes de ir

---

## 🎯 Prioridades Estratégicas Derivadas

### Técnicas
1. OCR de alta precisión para DCI
2. Base de datos de bioequivalencia actualizada
3. Integración con petitorios de EPS
4. Sistema de stock en tiempo real

### UX/Comunicación
1. Evitar lenguaje de "económico = inferior"
2. Posicionar como "decisión respaldada por ciencia"
3. Transparencia total de certificaciones
4. Empoderar al usuario con información

### Modelo de Negocio
1. B2B con aseguradoras (ahorro en reembolsos)
2. Valor agregado para usuarios de seguros privados
3. Accountability de farmacias
4. Data predictiva para optimización de inventarios

---

## ⚠️ Riesgos Identificados

1. **Desconfianza cultural hacia genéricos**
   - Mitigación: Respaldo científico y sello de colegios profesionales

2. **Complejidad de integración con seguros**
   - Mitigación: Empezar con 2-3 EPS principales y escalar

3. **Resistencia de farmacias**
   - Mitigación: Ofrecer valor (vitrina digital, insights de demanda)

4. **Precisión del OCR**
   - Mitigación: Entrenamiento con dataset médico específico + validación humana

---

**Fecha**: 28 de enero de 2026  
**Fuente**: Consulta con especialista médico  
**Estado**: Información validada para desarrollo de producto
