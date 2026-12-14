# Informe de laboratorio 2: sumadores, sumador/restador, reto de la caldera y displays de 7 segmentos

**Curso:** Electrónica Digital I · **Fecha del informe:** 14 de diciembre de 2026

**Integrantes:**

- Nicolás Alexander Coronado Pérez (ncoronado@unal.edu.co)
- Juan Sebastián Ahumada Sierra (juahumadas@unal.edu.co)
- Pedro Alejandro Arguello Rivera (paarguellori@unal.edu.co)


## Resumen

Diseñamos en Verilog los bloques que pide la guía del Laboratorio 2:

- un sumador completo de 1 bit, escrito de dos formas (operadores lógicos y primitivas);
- un sumador de 4 bits con acarreo en serie, hecho con cuatro instancias del de 1 bit;
- un sumador/restador de 4 bits por complemento a 2;
- el reto de la caldera (PROCESS, PERFECT y BURN a partir de R = T − L, sin comparadores);
- un sistema que muestra A ± B en tres displays de 7 segmentos (signo, decenas y unidades).

Cada bloque tiene un testbench exhaustivo y autoverificado. Simulamos con Icarus Verilog 12.0: los cuatro testbenches recorren todas las combinaciones de entrada de sus módulos (1 792 vectores de prueba en total) y terminan en **PASS**. Una prueba de mutaciones muestra que los testbenches sí detectan errores. Los tres proyectos compilan en Quartus Prime Lite 25.1 para la EP4CE6E22C8 de la tarjeta CoreEP4CE6 sin errores, con 10, 13 y 31 elementos lógicos.

**Implementación.** Después de verificar cada diseño por simulación, asignamos los pines para la CoreEP4CE6, generamos los archivos de programación (`.sof`) y armamos el montaje de entradas y salidas en la protoboard (§6 y §7). Los resultados de este informe son los de simulación y compilación.

## 1. Objetivos

- Diseñar sumadores con lógica combinacional y describirlos en HDL, instanciando módulos.
- Reutilizar el sumador de 4 bits como restador mediante complemento a 2.
- Resolver el reto de la caldera usando solo el sumador/restador y lógica combinacional adicional.
- Convertir el resultado a BCD y mostrarlo en displays de 7 segmentos con signo.
- Verificar cada diseño por simulación y llevar el flujo de Quartus hasta el archivo de programación de la FPGA.

## 2. Marco teórico breve

**Sumador completo.** Suma dos bits (A y B) y un acarreo de entrada (Ci), y entrega el bit de suma (So) y el acarreo de salida (Co). De la tabla de verdad de la guía, con mapas de Karnaugh:

$$S_o = A \oplus B \oplus C_i \qquad C_o = A\,B + C_i\,(A \oplus B)$$

**Tabla 1.** Tabla de verdad del sumador completo (de la guía).

| A | B | Ci | Co | So |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 | 1 |
| 0 | 1 | 0 | 0 | 1 |
| 0 | 1 | 1 | 1 | 0 |
| 1 | 0 | 0 | 0 | 1 |
| 1 | 0 | 1 | 1 | 0 |
| 1 | 1 | 0 | 1 | 0 |
| 1 | 1 | 1 | 1 | 1 |

**Complemento a 2.** Para restar se suma el complemento a 2 del sustraendo: $A - B = A + (\sim B + 1)$. Con 4 bits, $A + \sim B + 1 = A + (16 - B) = 16 + (A - B)$. Por eso:

- si $A \ge B$, la suma llega a 16 o más y el acarreo de salida es $C_o = 1$; los 4 bits de salida son $A - B$;
- si $A < B$, la suma queda por debajo de 16, $C_o = 0$, y los 4 bits son $A - B$ en complemento a 2 (por ejemplo, $3 - 7 = 1100_2 = -4$).

Esta propiedad es la que usamos en el reto de la caldera y en el detector de signo.

**BCD y display de 7 segmentos.** En BCD cada dígito decimal ocupa 4 bits; los códigos 1010 a 1111 no son válidos. Un display de cátodo común enciende un segmento con un 1 en su ánodo; uno de ánodo común, con un 0 en su cátodo.

## 3. Herramientas y materiales

**Tabla 2.** Herramientas y materiales.

| Elemento | Uso |
|---|---|
| Icarus Verilog 12.0 (`iverilog`, `vvp`) | Compilación y simulación de los testbenches |
| Python con matplotlib | Dibujar las formas de onda a partir de los `.vcd` de la simulación |
| Quartus Prime Lite 25.1std (Linux) | Síntesis, ajuste, temporización y archivo `.sof` |
| Tarjeta Waveshare CoreEP4CE6 (FPGA Cyclone IV E EP4CE6E22C8N) sobre la placa base DVK601 | Dispositivo destino de la compilación |
| Programador USB-Blaster | Carga del `.sof` por JTAG (§7) |
| 9 interruptores, 9 resistencias de 10 kΩ, 3 displays de 7 segmentos, 16 resistencias de 330 Ω y 1 LED | Entradas y salidas (§6.4) |

**Por qué el dispositivo es EP4CE6E22C8 y no el de la guía.** La guía de Quartus usa la referencia EP4CE10E22C8. La tarjeta del kit que tenemos trae una EP4CE6E22C8N (leída en el chip), así que los proyectos usan EP4CE6E22C8. Los dos dispositivos son de la familia Cyclone IV E, con el mismo encapsulado de 144 pines.

## 4. Diseño en HDL

Dejamos todo el código en `codigo/src/` y los testbenches en `codigo/tb/`. Cada archivo empieza con `` `timescale 1ns/1ps``. Los listados de esta sección son los archivos completos.

### 4.1 Parte 1: sumador completo de 1 bit

Lo escribimos de las dos formas que pide la guía. Las dos implementan las mismas ecuaciones de §2, y el testbench comprueba que coinciden en las 8 combinaciones (§5).

![Sumador completo de 1 bit](imagenes/lab2_sumador_1bit.png)

*Figura 1. Sumador completo de 1 bit. Los nombres de las compuertas son los de las instancias de `sum1bit_prim.v`. Diagrama nuestro ([PDF](diagramas_pdf/lab2_sumador_1bit.pdf)).*

**Con operadores lógicos** (`sum1bit.v`): el sintetizador decide cómo implementar las expresiones.

```verilog
`timescale 1ns/1ps
// Sumador completo de 1 bit (operadores logicos, ecuaciones de Karnaugh)
//   So = A xor B xor Ci
//   Co = A.B + Ci.(A xor B)
module sum1bit (
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);
    assign So = A ^ B ^ Ci;
    assign Co = (A & B) | (Ci & (A ^ B));
endmodule
```

**Con primitivas** (`sum1bit_prim.v`): cada compuerta se instancia explícitamente, como en la Figura 1.

```verilog
`timescale 1ns/1ps
// Sumador completo de 1 bit descrito con primitivas de Verilog
module sum1bit_prim (
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);
    wire x, a1, a2;

    xor g_x   (x,  A, B);      // x = A ^ B
    xor g_so  (So, x, Ci);     // So = x ^ Ci
    and g_a1  (a1, A, B);      // A.B
    and g_a2  (a2, Ci, x);     // Ci.(A^B)
    or  g_co  (Co, a1, a2);    // Co = A.B + Ci.(A^B)
endmodule
```

### 4.2 Parte 1: sumador de 4 bits

Cuatro instancias de `sum1bit` en cascada: el acarreo de salida de cada etapa es el acarreo de entrada de la siguiente (c1, c2 y c3).

![Sumador de 4 bits](imagenes/lab2_sumador_4bits.png)

*Figura 2. Sumador de 4 bits con acarreo en serie ([PDF](diagramas_pdf/lab2_sumador_4bits.pdf)).*

```verilog
`timescale 1ns/1ps
// Sumador de 4 bits: 4 sumadores de 1 bit en cascada (acarreo en serie)
module sum4bit (
    input  [3:0] A,
    input  [3:0] B,
    input        Ci,
    output [3:0] So,
    output       Co
);
    wire c1, c2, c3;

    sum1bit u0 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(So[0]), .Co(c1));
    sum1bit u1 (.A(A[1]), .B(B[1]), .Ci(c1), .So(So[1]), .Co(c2));
    sum1bit u2 (.A(A[2]), .B(B[2]), .Ci(c2), .So(So[2]), .Co(c3));
    sum1bit u3 (.A(A[3]), .B(B[3]), .Ci(c3), .So(So[3]), .Co(Co));
endmodule
```

### 4.3 Parte 2: sumador/restador de 4 bits

Reutilizamos `sum4bit` sin cambiarlo y añadimos cuatro XOR, como en el circuito de la guía. La señal `Sel` hace dos cosas:

- controla las XOR: con `Sel = 0` pasa B sin cambios, y con `Sel = 1` pasa su complemento a 1 (`~B`);
- entra como acarreo inicial (`Ci`), que aporta el +1 del complemento a 2.

En Verilog las cuatro XOR se escriben en una línea: `B ^ {4{Sel}}` replica `Sel` cuatro veces.

![Sumador/restador de 4 bits](imagenes/lab2_sumador_restador.png)

*Figura 3. Sumador/restador de 4 bits ([PDF](diagramas_pdf/lab2_sumador_restador.pdf)).*

```verilog
`timescale 1ns/1ps
// Sumador/restador de 4 bits reutilizando sum4bit
//   Sel = 0 -> A + B
//   Sel = 1 -> A - B = A + (~B) + 1   (Sel entra como acarreo inicial)
// En resta: Co = 1 -> resultado >= 0 ; Co = 0 -> resultado negativo (complemento a 2)
module addsub4 (
    input  [3:0] A,
    input  [3:0] B,
    input        Sel,
    output [3:0] So,
    output       Co
);
    wire [3:0] Bx = B ^ {4{Sel}};   // XOR: invierte B cuando Sel = 1

    sum4bit u_sum (.A(A), .B(Bx), .Ci(Sel), .So(So), .Co(Co));
endmodule
```

**Ejemplos de la guía**, comprobados en la simulación (§5.2):

- $7 - 5$: $0111 + 1010 + 1 = 1\,0010$, es decir, So = 0010 = 2 y Co = 1 (resultado no negativo).
- $3 - 7$: $0011 + 1000 + 1 = 0\,1100$, es decir, So = 1100 (−4 en complemento a 2) y Co = 0 (negativo).

### 4.4 Reto de diseño: control térmico de la caldera

**Especificación (de la guía).** Entradas T[3:0] (temperatura medida), L[3:0] (temperatura objetivo) y Sel (modo resta). Se debe calcular R = T − L con el sumador/restador, sin comparadores dedicados ni microcontroladores, y encender:

- PROCESS_LED si R < 0 (producto en fabricación);
- PERFECT_LED si R = 0 (condición ideal);
- BURN_LED si R > 0 (producto quemado).

**Diseño.** Con `Sel = 1`, el sumador/restador entrega R = T − L (4 bits) y Co. Por §2, Co = 1 si y solo si T ≥ L. Añadimos:

- una NOR de 4 entradas sobre R, que vale 1 cuando R = 0 (`zero`);
- dos inversores: uno para PROCESS = ~Co y otro que da ~zero;
- dos AND: PERFECT = Co · zero y BURN = Co · ~zero.

En forma de ecuaciones:

$$\text{zero} = \overline{R_3 + R_2 + R_1 + R_0} \qquad \text{PROCESS} = \overline{C_o} \qquad \text{PERFECT} = C_o\,\text{zero} \qquad \text{BURN} = C_o\,\overline{\text{zero}}$$

![Reto de la caldera](imagenes/lab2_caldera.png)

*Figura 4. Reto de la caldera: sumador/restador más una NOR, dos inversores y dos AND ([PDF](diagramas_pdf/lab2_caldera.pdf)).*

```verilog
`timescale 1ns/1ps
// Reto: control termico de caldera. R = T - L con el sumador/restador (Sel = 1).
//   R < 0 -> PROCESS (en fabricacion)   R = 0 -> PERFECT   R > 0 -> BURN
// Solo logica combinacional; sin comparadores dedicados.
// Con Sel = 1: Co = 1 <=> T >= L ; So = T - L (mod 16).
module caldera (
    input  [3:0] T,
    input  [3:0] L,
    input        Sel,
    output       PERFECT_LED,
    output       PROCESS_LED,
    output       BURN_LED
);
    wire [3:0] R;
    wire       Co;

    addsub4 u_as (.A(T), .B(L), .Sel(Sel), .So(R), .Co(Co));

    wire zero = ~(R[3] | R[2] | R[1] | R[0]);   // R == 0

    assign PERFECT_LED = Co & zero;
    assign PROCESS_LED = ~Co;
    assign BURN_LED    = Co & ~zero;
endmodule
```

**Tabla 3.** Lógica de salida de la caldera.

| Condición | Co | zero | PROCESS | PERFECT | BURN |
|---|---|---|---|---|---|
| T < L | 0 | 0 | 1 | 0 | 0 |
| T = L | 1 | 1 | 0 | 1 | 0 |
| T > L | 1 | 0 | 0 | 0 | 1 |

En la tabla no aparece la combinación Co = 0 y zero = 1: si T < L, R es la diferencia en complemento a 2, entre −15 y −1, y nunca vale 0000. Por eso el término Co en PERFECT es redundante: `PERFECT = zero` daría el mismo resultado. La prueba de mutaciones lo confirma (§5.4, mutación M4). Lo dejamos porque hace explícita la condición T ≥ L; su costo es, a lo sumo, una entrada más en una compuerta.

**Entrada Sel.** La guía pone Sel como entrada, así que la dejamos en un interruptor. El reto solo tiene sentido con Sel = 1; con Sel = 0 el circuito suma T + L y los LED no representan la comparación. En el testbench Sel está fija en 1.

### 4.5 Segunda parte: A ± B en displays de 7 segmentos

La guía describe cinco bloques en cascada: sumador/restador, detector de signo, cálculo de magnitud, conversor binario a BCD y decodificador BCD a 7 segmentos, más el display de signo. Los organizamos en tres módulos (`signo_mag`, `bin2bcd` y `bcd7seg`) y un módulo superior (`top_display`).

![Sistema de displays](imagenes/lab2_sistema_displays.png)

*Figura 5. A ± B en tres displays: signo, decenas y unidades ([PDF](diagramas_pdf/lab2_sistema_displays.pdf)).*

**Tabla 4.** Correspondencia entre los bloques de la guía y nuestros módulos.

| Bloque de la guía | Dónde está en nuestro diseño |
|---|---|
| 4.1 Sumador/restador (`R[4:0]`) | `addsub4`, instanciado dentro de `signo_mag` (So y Co hacen el papel de R) |
| 4.2 Detector de signo | `signo_mag`: `signo = Op · ~Co` |
| 4.3 Cálculo de magnitud (complemento a 2) | `signo_mag`: `~So + 1` si el resultado es negativo |
| 4.4 Conversor binario a BCD | `bin2bcd` |
| 4.5 Decodificador BCD a 7 segmentos | `bcd7seg`, dos instancias (`u_d` y `u_u`) |
| 4.6 Display de signo | `top_display`: salida `seg_signo_g` |

**Signo y magnitud** (`signo_mag.v`). Une el detector de signo y el cálculo de magnitud de la guía:

- Signo: solo una resta puede dar negativo, y por §2 eso pasa cuando Co = 0. Por eso `signo = Op · ~Co`. La guía propone que el sumador/restador entregue un resultado R[4:0] de 5 bits y que el detector de signo lo analice; usar Co es equivalente y evita construir ese resultado con signo.
- Magnitud en una resta negativa: es el complemento a 2 de So, `~So + 1`. Con 4 bits alcanza para todo el rango, de 1 a 15.
- Magnitud en una resta no negativa: So directamente, de 0 a 15.
- Magnitud en una suma: {Co, So}, porque el acarreo es el bit 4; va de 0 a 30.

Resumido:

$$\text{signo} = Op\,\overline{C_o} \qquad |R| = \begin{cases} 16\,C_o + S_o & Op = 0 \\ S_o & Op = 1,\ C_o = 1 \\ \overline{S_o} + 1 & Op = 1,\ C_o = 0 \end{cases}$$

```verilog
`timescale 1ns/1ps
// Parte 2 (displays): A,B de 4 bits sin signo, Op (0 suma, 1 resta)
// Salidas: signo y magnitud de 5 bits (0..30)
module signo_mag (
    input  [3:0] A,
    input  [3:0] B,
    input        Op,
    output       signo,
    output [4:0] mag
);
    wire [3:0] So;
    wire       Co;

    addsub4 u_as (.A(A), .B(B), .Sel(Op), .So(So), .Co(Co));

    // resta con Co=0 -> negativo: magnitud = complemento a 2 de So
    assign signo = Op & ~Co;
    wire [3:0] neg = ~So + 4'd1;

    assign mag = signo ? {1'b0, neg}
               : Op    ? {1'b0, So}     // resta, resultado >= 0
               :         {Co, So};      // suma: el acarreo es el bit 4
endmodule
```

**Binario a BCD** (`bin2bcd.v`). La magnitud va de 0 a 30, así que las decenas solo pueden ser 0, 1, 2 o 3. La guía dice "por ejemplo 0, 1 o 2", pero 15 + 15 = 30 necesita el 3. Comparamos con 10, 20 y 30 y restamos para obtener las unidades (la restricción de no usar comparadores es solo del reto de la caldera, así que aquí los operadores `>=` son válidos), lo que cumple $N = 10 \times \text{decenas} + \text{unidades}$.

```verilog
`timescale 1ns/1ps
// Binario (0..30) -> BCD: decenas (0..3) y unidades (0..9)
module bin2bcd (
    input  [4:0] mag,
    output [3:0] decenas,
    output [3:0] unidades
);
    assign decenas  = (mag >= 5'd30) ? 4'd3 :
                      (mag >= 5'd20) ? 4'd2 :
                      (mag >= 5'd10) ? 4'd1 : 4'd0;

    wire [4:0] resto = mag - ((mag >= 5'd30) ? 5'd30 :
                              (mag >= 5'd20) ? 5'd20 :
                              (mag >= 5'd10) ? 5'd10 : 5'd0);
    assign unidades = resto[3:0];
endmodule
```

**BCD a 7 segmentos** (`bcd7seg.v`). Es una tabla de verdad escrita con `case`. Los códigos 10 a 15 apagan el display, una de las dos opciones de la guía. El parámetro `COMMON_ANODE` invierte las salidas para un display de ánodo común, porque la guía pide verificar el tipo de display antes de implementar.

![Segmentos del display](imagenes/lab2_segmentos.png)

*Figura 6. Correspondencia entre los segmentos y los bits de `seg[6:0]` ([PDF](diagramas_pdf/lab2_segmentos.pdf)).*

```verilog
`timescale 1ns/1ps
// Decodificador BCD -> 7 segmentos. seg = {g,f,e,d,c,b,a}
// COMMON_ANODE = 1 -> segmento activo en 0 ; 0 -> activo en 1 (catodo comun)
// Entradas 10..15 (invalidas en BCD): display apagado.
module bcd7seg #(parameter COMMON_ANODE = 0) (
    input      [3:0] digito,
    output     [6:0] seg
);
    reg [6:0] s;   // activo en alto
    always @* begin
        case (digito)
            4'd0: s = 7'b0111111;
            4'd1: s = 7'b0000110;
            4'd2: s = 7'b1011011;
            4'd3: s = 7'b1001111;
            4'd4: s = 7'b1100110;
            4'd5: s = 7'b1101101;
            4'd6: s = 7'b1111101;
            4'd7: s = 7'b0000111;
            4'd8: s = 7'b1111111;
            4'd9: s = 7'b1101111;
            default: s = 7'b0000000;
        endcase
    end
    assign seg = COMMON_ANODE ? ~s : s;
endmodule
```

**Módulo superior** (`top_display.v`). Instancia los bloques anteriores. La guía define para el display de signo una salida `seg_signo[6:0]` que muestra "−" (solo el segmento g) con signo = 1 y queda apagada con signo = 0. Como los segmentos a a f de ese display siempre están apagados, simplificamos esa salida a un solo bit, `seg_signo_g`, y dejamos los otros seis segmentos sin conectar.

```verilog
`timescale 1ns/1ps
// Top Parte 2: A +/- B mostrado como signo, decenas y unidades en displays de 7 segmentos.
// COMMON_ANODE = 0 -> displays de catodo comun (segmento activo en 1). Cambiar a 1 para anodo comun.
module top_display #(parameter COMMON_ANODE = 0) (
    input  [3:0] A,
    input  [3:0] B,
    input        Op,          // 0 suma, 1 resta
    output [6:0] seg_unidades,
    output [6:0] seg_decenas,
    output       seg_signo_g  // solo el segmento g del display de signo
);
    wire       signo;
    wire [4:0] mag;
    wire [3:0] dec, uni;

    signo_mag u_sm (.A(A), .B(B), .Op(Op), .signo(signo), .mag(mag));
    bin2bcd   u_bcd (.mag(mag), .decenas(dec), .unidades(uni));
    bcd7seg #(.COMMON_ANODE(COMMON_ANODE)) u_u (.digito(uni), .seg(seg_unidades));
    bcd7seg #(.COMMON_ANODE(COMMON_ANODE)) u_d (.digito(dec), .seg(seg_decenas));

    assign seg_signo_g = COMMON_ANODE ? ~signo : signo;
endmodule
```

**Decisión de presentación.** El display de decenas muestra 0 cuando el resultado tiene una sola cifra (3 − 7 se ve como "−04"). La guía no pide apagar ese cero; se podría hacer apagando el display de decenas cuando valen 0.

### 4.6 Módulos superiores para la tarjeta

Los LED L1 a L4 de la CoreEP4CE6 encienden con un 0: según el esquema de Waveshare tienen el ánodo a 3,3 V. Por eso los módulos superiores de la tarjeta invierten las salidas que van a esos LED.

```verilog
`timescale 1ns/1ps
// Top para la placa CoreEP4CE6: sumador/restador de 4 bits
// Entradas A,B,Sel por interruptores externos; So en los LED L1-L4 (activos en bajo); Co en un pin.
module top_addsub (
    input  [3:0] A,
    input  [3:0] B,
    input        Sel,
    output [3:0] LED,   // L1..L4, activos en bajo
    output       Co
);
    wire [3:0] So;
    addsub4 u (.A(A), .B(B), .Sel(Sel), .So(So), .Co(Co));
    assign LED = ~So;
endmodule
```

```verilog
`timescale 1ns/1ps
// Top para la placa CoreEP4CE6: reto caldera.
// LED[0]=L1=PROCESS, LED[1]=L2=PERFECT, LED[2]=L3=BURN (activos en bajo en la placa)
module top_caldera (
    input  [3:0] T,
    input  [3:0] L,
    input        Sel,
    output [2:0] LED
);
    wire perfect, process, burn;
    caldera u (.T(T), .L(L), .Sel(Sel),
               .PERFECT_LED(perfect), .PROCESS_LED(process), .BURN_LED(burn));
    assign LED = ~{burn, perfect, process};
endmodule
```

## 5. Verificación por simulación

### 5.1 Método

Cada testbench recorre todas las combinaciones de entrada, calcula el resultado esperado con aritmética de Verilog (un modelo independiente del circuito) y compara con `!==`, que también detecta valores `x` o `z`. Al final imprime **PASS** o **FAIL** con el número de errores, y guarda un `.vcd` con todas las señales. Además imprime los casos de validación de la guía.

**Tabla 5.** Testbenches y cobertura.

| Testbench | Módulos que prueba | Combinaciones | Qué compara |
|---|---|---|---|
| `tb_sum.v` | `sum1bit`, `sum1bit_prim`, `sum4bit`, `addsub4` | 16 × 16 × 2 = 512 | Suma de 1 bit (las dos versiones), suma de 4 bits con Ci = 0 y 1, y suma/resta con Sel = 0 y 1 |
| `tb_caldera.v` | `caldera` (Sel = 1) | 16 × 16 = 256 | PROCESS, PERFECT y BURN contra T < L, T = L y T > L |
| `tb_display.v` | `top_display` (cátodo común) | 16 × 16 × 2 = 512 | Los dos displays y el signo contra el resultado decimal de A ± B |
| `tb_tops.v` | `top_addsub`, `top_caldera`, `top_display` (ánodo común) | 512 | Inversión de los LED de la tarjeta y que el modo de ánodo común sea el complemento exacto del de cátodo común |

`tb_tops.v` cubre los módulos que van a la tarjeta, que son los que se programan.

**Cómo se reproduce.** Desde la carpeta `codigo/`:

```bash
bash run_all.sh sim
```

El script compila cada testbench con `iverilog -Wall`, lo ejecuta con `vvp`, guarda la salida en `sim/*.log` y se detiene con error si algún testbench no imprime PASS. La compilación con `-Wall` no dio ninguna advertencia ([registro](evidencias/simulacion/compilacion_iverilog.log)).

**Por qué Icarus Verilog.** La guía de Quartus usa el simulador de Intel (Questa/ModelSim), que no teníamos instalado. Icarus Verilog es un simulador de código abierto que lee el mismo Verilog estándar y genera archivos `.vcd` que abre cualquier visor de ondas, así que el resultado no depende de la herramienta.

### 5.2 Resultados

Salida completa de la simulación (Icarus Verilog 12.0, 14 de diciembre de 2026). Los archivos están en [`evidencias/simulacion/`](evidencias/simulacion/).

```text
VCD info: dumpfile tb_sum.vcd opened for output.
7-5 = 2 (esperado 2) Co=1
3-7 = 1100 (esperado 1100) Co=0
PASS tb_sum: 512 combinaciones sin errores
../tb/tb_sum.v:55: $finish called at 2570000 (1ps)
VCD info: dumpfile tb_caldera.vcd opened for output.
T<L (5,9)  PERFECT=0 PROCESS=1 BURN=0
T=L (9,9)  PERFECT=1 PROCESS=0 BURN=0
T>L (12,9) PERFECT=0 PROCESS=0 BURN=1
PASS tb_caldera: 256 combinaciones sin errores
../tb/tb_caldera.v:33: $finish called at 1295000 (1ps)
VCD info: dumpfile tb_display.vcd opened for output.
15+15 -> dec=1001111 uni=0111111 signo=0 (esperado 30)
3-7   -> dec=0111111 uni=1100110 signo=1 (esperado -4)
PASS tb_display: 512 combinaciones sin errores
../tb/tb_display.v:37: $finish called at 2570000 (1ps)
VCD info: dumpfile tb_tops.vcd opened for output.
PASS tb_tops: 512 combinaciones sin errores
../tb/tb_tops.v:46: $finish called at 2560000 (1ps)
```

**Tabla 6.** Casos de validación de la guía.

| Caso | Entradas | Resultado simulado | Esperado | Cumple |
|---|---|---|---|---|
| Resta positiva | A = 7, B = 5, Sel = 1 | So = 0010 (2), Co = 1 | 2, Co = 1 | Sí |
| Resta negativa | A = 3, B = 7, Sel = 1 | So = 1100, Co = 0 | 1100 (−4), Co = 0 | Sí |
| Caldera, T < L | T = 5, L = 9 | PROCESS = 1, PERFECT = 0, BURN = 0 | Producto en fabricación | Sí |
| Caldera, T = L | T = 9, L = 9 | PROCESS = 0, PERFECT = 1, BURN = 0 | Condición ideal | Sí |
| Caldera, T > L | T = 12, L = 9 | PROCESS = 0, PERFECT = 0, BURN = 1 | Producto quemado | Sí |
| Suma máxima | A = 15, B = 15, Op = 0 | decenas = 1001111 (3), unidades = 0111111 (0), signo = 0 | 30 | Sí |
| Resta negativa en displays | A = 3, B = 7, Op = 1 | decenas = 0111111 (0), unidades = 1100110 (4), signo = 1 | −4 | Sí |

### 5.3 Formas de onda

No usamos GTKWave. Dibujamos las formas de onda directamente de los `.vcd` que genera la simulación, con Python y matplotlib, y mostramos una ventana de cada testbench. Los `.vcd` completos están en `evidencias/simulacion/` y se pueden abrir con GTKWave.

![Forma de onda de tb_sum](imagenes/onda_tb_sum.png)

*Figura 7. `tb_sum`, A = 7 y B de 0 a 15; Sel alterna entre suma (0) y resta (1) cada 5 ns. Entre 1175 y 1180 ns está el caso 7 − 5: So = 0010 y Co = 1. Desde B = 8, las restas dan Co = 0 (resultado negativo en complemento a 2). [PDF](diagramas_pdf/onda_tb_sum.pdf)*

![Forma de onda de tb_caldera](imagenes/onda_tb_caldera.png)

*Figura 8. `tb_caldera`, T = 9 y L de 0 a 15. BURN está encendido mientras L < 9, PERFECT solo en L = 9 (R = 0, zero = 1) y PROCESS desde L = 10, cuando Co pasa a 0. [PDF](diagramas_pdf/onda_tb_caldera.pdf)*

![Forma de onda de tb_display, A = 3](imagenes/onda_tb_display.png)

*Figura 9. `tb_display`, A = 3 y B de 0 a 15. Los displays aparecen decodificados al dígito que muestran. En las restas con B > 3 el signo se enciende y la magnitud es B − 3. [PDF](diagramas_pdf/onda_tb_display.pdf)*

![Forma de onda de tb_display, A = 15](imagenes/onda_tb_display_15.png)

*Figura 10. `tb_display`, A = 15 y B de 0 a 15, más los dos casos finales: 15 + 15 = 30 (decenas 3, unidades 0) y 3 − 7 = −4. [PDF](diagramas_pdf/onda_tb_display_15.pdf)*

### 5.4 Prueba de mutaciones

Un testbench que siempre dice PASS no prueba nada. Para comprobar que los nuestros detectan errores, introdujimos a propósito un error en una copia del código y corrimos el testbench correspondiente.

**Tabla 7.** Prueba de mutaciones ([registro](evidencias/simulacion/prueba_de_mutaciones.txt)).

| Mutación | Error introducido | Resultado del testbench |
|---|---|---|
| M1 | `sum1bit`: Co = A·B, sin el término Ci·(A ⊕ B) | FAIL, 690 errores |
| M2 | `addsub4`: Ci = 0, sin el +1 del complemento a 2 | FAIL, 258 errores |
| M3 | `caldera`: BURN = ~zero, sin Co | FAIL, 120 errores |
| M4 | `caldera`: PERFECT = zero, sin Co | PASS (mutación equivalente, §4.4) |
| M5 | `signo_mag`: magnitud negativa = ~So, sin el +1 | FAIL, 120 errores |
| M6 | `bcd7seg`: el 7 con el segmento f encendido | FAIL, 44 errores |
| M7 | `top_caldera`: LED sin invertir | FAIL, 512 errores |

Seis de las siete mutaciones fueron detectadas. La que pasó (M4) no es una falla del testbench: el circuito mutado es lógicamente igual al original, como explicamos en §4.4.

## 6. Implementación en Quartus

### 6.1 Proyectos

Hicimos un proyecto por cada diseño que va a la tarjeta: `top_addsub` (Parte 1 y sumador/restador), `top_caldera` (reto) y `top_display` (segunda parte). Los archivos `.qsf` de `codigo/quartus/` fijan la familia Cyclone IV E, el dispositivo EP4CE6E22C8, el estándar de E/S de 3,3 V LVTTL, los archivos fuente y los pines. El script compila los tres desde `codigo/` y se detiene si alguno falla:

```bash
bash run_all.sh build
```

### 6.2 Resultados de la compilación

Compilamos con Quartus Prime Lite 25.1std, Build 1129, en Linux, el 14 de diciembre de 2026, con `bash run_all.sh build` desde `codigo/`. Los tres terminaron con 0 errores. Los reportes, el registro de mensajes de cada compilación (`flow.log`) y los archivos `.sof` están en [`evidencias/quartus/`](evidencias/quartus/).

**Tabla 8.** Recursos usados y retardo máximo.

| Proyecto | Elementos lógicos | Registros | Pines | Retardo máximo entrada → salida | Advertencias (resumen de Quartus) |
|---|---|---|---|---|---|
| `top_addsub` | 10 / 6 272 (< 1 %) | 0 | 14 / 92 | 14.787 ns | 13 |
| `top_caldera` | 13 / 6 272 (< 1 %) | 0 | 12 / 92 | 17.867 ns | 13 |
| `top_display` | 31 / 6 272 (< 1 %) | 0 | 24 / 92 | 16.273 ns | 15 |

**Retardo máximo.** Lo obtuvimos con el Timing Analyzer de Quartus, modelo lento de peor caso, como el camino más largo de cualquier entrada a cualquier salida ([script](evidencias/quartus/retardo_maximo_sta.tcl) y [resultado](evidencias/quartus/retardo_maximo_sta.txt)). Incluye los búferes de los pines. Con interruptores y LED, que cambian en milisegundos, estos retardos no se notan.

**Advertencias.** El número de la Tabla 8 es el que da Quartus al final de cada compilación (última línea de `flow.log`). Las revisamos todas; ninguna indica un error de diseño:

- **No hay reloj ni archivo `.sdc`** (advertencias 332068 y 332012): son circuitos combinacionales, sin reloj.
- **Faltan asignaciones de E/S** (15714): Quartus avisa que no definimos la corriente de salida de los pines; usa la de fábrica, 8 mA (reporte del Fitter).
- **Requisitos de las interfaces de 3,3 V** (169177): es un recordatorio general de la nota AN 447 de Intel.
- **Número de procesadores** (18236) y **LogicLock** (292013): son de la herramienta y no afectan el diseño.
- **Salida fija en `top_display`** (13024 y 13410): el segmento b del display de decenas queda fijo en 1. Es correcto: las decenas solo valen 0, 1, 2 o 3, y los cuatro dígitos encienden el segmento b. Quartus lo simplifica a una constante.

### 6.3 Asignación de pines

Tomamos los pines del archivo oficial de Waveshare `EP4CE6-pin-conf.txt` (copia en el material del curso), que también da la posición en los cabezales de la DVK601. Las entradas van al cabezal `32I/Os_1`; las salidas a displays, al cabezal `16I/Os_1`.

**Tabla 9.** Pines de las entradas (iguales en los tres proyectos).

| Señal en `top_addsub` / `top_display` | Señal en `top_caldera` | Pin de la FPGA | Posición en la DVK601 |
|---|---|---|---|
| A[0] | T[0] | 59 | 32I/Os_1, posición 32 |
| A[1] | T[1] | 60 | 32I/Os_1, posición 31 |
| A[2] | T[2] | 64 | 32I/Os_1, posición 30 |
| A[3] | T[3] | 65 | 32I/Os_1, posición 29 |
| B[0] | L[0] | 66 | 32I/Os_1, posición 28 |
| B[1] | L[1] | 67 | 32I/Os_1, posición 27 |
| B[2] | L[2] | 68 | 32I/Os_1, posición 26 |
| B[3] | L[3] | 69 | 32I/Os_1, posición 25 |
| Sel / Op | Sel | 70 | 32I/Os_1, posición 24 |

**Tabla 10.** Pines de las salidas.

| Proyecto | Señal | Pin de la FPGA | Dónde se ve |
|---|---|---|---|
| `top_addsub` | LED[0..3] = ~So[0..3] | 3, 7, 10, 11 | LED L1 a L4 de la CoreEP4CE6 (jumpers L1JMP a L4JMP puestos) |
| `top_addsub` | Co | 58 | LED externo, 16I/Os_1 posición 1 |
| `top_caldera` | LED[0] = ~PROCESS, LED[1] = ~PERFECT, LED[2] = ~BURN | 3, 7, 10 | LED L1, L2 y L3 |
| `top_display` | seg_unidades[0..6] (a a g) | 58, 55, 54, 53, 52, 51, 50 | Display de unidades, 16I/Os_1 posiciones 1 a 7 |
| `top_display` | seg_decenas[0..6] (a a g) | 49, 46, 44, 43, 42, 39, 38 | Display de decenas, 16I/Os_1 posiciones 8 a 14 |
| `top_display` | seg_signo_g | 34 | Segmento g del display de signo, 16I/Os_1 posición 15 |

El reporte `.pin` de Quartus confirma que cada señal quedó en el pin pedido.

**Precaución.** El mismo archivo de Waveshare asigna varios de estos pines (34 a 70) a señales de módulos opcionales de la DVK601, como la memoria SDRAM. Por eso, al usar estos cabezales no conectamos ningún módulo en ellos.

### 6.4 Conexión de entradas y salidas

Las E/S de la FPGA son de 3,3 V, así que hicimos el montaje de forma que ningún pin reciba 5 V.

![Conexión de entradas y salidas](imagenes/lab2_conexion_electrica.png)

*Figura 11. Conexión de un interruptor, de un segmento de display y de los LED de la tarjeta ([PDF](diagramas_pdf/lab2_conexion_electrica.pdf)).*

**Tabla 11.** Conexiones que hicimos para `top_display`. Los otros dos proyectos usan las mismas entradas; sus salidas son los LED de la tarjeta y, en `top_addsub`, un LED para Co conectado como un segmento.

| Elemento | Extremo 1 | Extremo 2 |
|---|---|---|
| Alimentación de la protoboard | DVK601 (pin de 3,3 V del cabezal) → riel de +3,3 V | DVK601 (pin de GND del cabezal) → riel de GND |
| Interruptor de A[0] (igual para A[1..3], B[0..3] y Op, con los pines de la Tabla 9) | Interruptor (terminal 1) → riel de +3,3 V | Interruptor (terminal 2) → 32I/Os_1 posición 32 (PIN_59) |
| Resistencia de 10 kΩ, *pull-down* de A[0] (igual para las otras 8 entradas) | Resistencia (terminal 1) → 32I/Os_1 posición 32 (PIN_59) | Resistencia (terminal 2) → riel de GND |
| Resistencia de 330 Ω del segmento a de unidades (igual para los 14 segmentos de unidades y decenas, con los pines de la Tabla 10) | Resistencia (terminal 1) → 16I/Os_1 posición 1 (PIN_58) | Resistencia (terminal 2) → display de unidades (ánodo del segmento a) |
| Display de unidades | Display (cátodo común) → riel de GND | Display (segundo pin de cátodo común, si lo tiene) → riel de GND |
| Display de decenas | Display (cátodo común) → riel de GND | Display (segundo pin de cátodo común, si lo tiene) → riel de GND |
| Resistencia de 330 Ω del signo | Resistencia (terminal 1) → 16I/Os_1 posición 15 (PIN_34) | Resistencia (terminal 2) → display de signo (ánodo del segmento g) |
| Display de signo | Display (cátodo común) → riel de GND | Display (segundo pin de cátodo común, si lo tiene) → riel de GND |
| Solo en `top_addsub`: resistencia de 330 Ω del LED de Co | Resistencia (terminal 1) → 16I/Os_1 posición 1 (PIN_58) | Resistencia (terminal 2) → LED de Co (ánodo) |
| Solo en `top_addsub`: LED de Co | LED (ánodo) ← resistencia de 330 Ω | LED (cátodo) → riel de GND |
| Jumpers L1JMP a L4JMP de la CoreEP4CE6 (en `top_addsub` y `top_caldera`) | Jumper (lado del LED Lx) | Jumper (lado del pin 3, 7, 10 u 11) |

En el display de signo, los ánodos de los segmentos a a f quedan sin conectar, así que esos segmentos siempre están apagados.

**Displays y alimentación.** Usamos displays de 7 segmentos de cátodo común, que corresponden al valor por defecto `COMMON_ANODE = 0`. Con displays de ánodo común bastaría poner `COMMON_ANODE = 1` en `top_display.v`, llevar el ánodo común a +3,3 V y recompilar; `tb_tops.v` ya verifica esa versión. La distribución de pines de cada segmento es la de la hoja de datos del display. Los rieles de +3,3 V y GND de la protoboard los tomamos de los pines de 3,3 V y GND de los cabezales de la DVK601.

Con 330 Ω, un segmento rojo con unos 2 V de caída toma

$$I_{seg} = \frac{V_{CCIO} - V_F}{R} \approx \frac{3.3\ \text{V} - 2\ \text{V}}{330\ \Omega} \approx 3.9\ \text{mA}$$

El reporte del Fitter de Quartus muestra que cada salida quedó configurada en 3.3-V LVTTL con una corriente de 8 mA, así que esos 3.9 mA están dentro de lo que el pin entrega.

## 7. Programación de la tarjeta

El procedimiento para cargar cada diseño en la CoreEP4CE6 es:

1. Conectar el programador al conector JTAG de la tarjeta y alimentarla.
2. Verificar con `jtagconfig` (o en el Programmer de Quartus) que aparece la EP4CE6.
3. Cargar el `.sof` del proyecto, que está en `evidencias/quartus/<proyecto>/`; por ejemplo:

```bash
quartus_pgm -m jtag -o "p;evidencias/quartus/top_caldera/top_caldera.sof"
```

4. Conectar las entradas y salidas según §6.4.

La Tabla 12 resume, para los casos de la guía, qué muestran los LED y los displays según el diseño. Sale de la simulación de los módulos superiores (`tb_tops.v` y `tb_display.v`), que ya incluye la inversión de los LED de la tarjeta.

**Tabla 12.** Salida en la tarjeta para los casos de la guía, según la simulación de los módulos superiores.

| Proyecto | Entradas | Salida |
|---|---|---|
| `top_addsub` | A = 0111, B = 0101, Sel = 1 (7 − 5) | L1 a L4 muestran 0010 (enciende solo L2); LED Co encendido |
| `top_addsub` | A = 0011, B = 0111, Sel = 1 (3 − 7) | L1 a L4 muestran 1100 (encienden L3 y L4); LED Co apagado |
| `top_addsub` | A = 1111, B = 0001, Sel = 0 (15 + 1) | L1 a L4 apagados (0000); LED Co encendido |
| `top_caldera` | T = 0101, L = 1001, Sel = 1 | Solo L1 (PROCESS) |
| `top_caldera` | T = 1001, L = 1001, Sel = 1 | Solo L2 (PERFECT) |
| `top_caldera` | T = 1100, L = 1001, Sel = 1 | Solo L3 (BURN) |
| `top_display` | A = 1111, B = 1111, Op = 0 | " 30" (signo apagado) |
| `top_display` | A = 0011, B = 0111, Op = 1 | "−04" |
| `top_display` | A = 1001, B = 1001, Op = 1 | " 00" |

## 8. Análisis

- **Reutilización.** El sumador/restador usa el sumador de 4 bits sin modificarlo: solo se agregan cuatro XOR y se conecta `Sel` al acarreo inicial. El reto de la caldera reutiliza a su vez el sumador/restador, y la segunda parte también. Un mismo bloque verificado sirve para tres diseños.
- **El acarreo como comparador.** En una resta, Co indica si el minuendo es mayor o igual que el sustraendo (§2). Con eso la caldera no necesita comparadores: una NOR que detecta R = 0 basta para separar "igual" de "mayor". Lo mismo da el signo en la segunda parte.
- **Redundancia de PERFECT.** El término Co en PERFECT es redundante (§4.4). La prueba de mutaciones lo dejó ver: la mutación M4 no cambia ninguna salida. Una prueba exhaustiva no solo encuentra errores, también muestra qué partes del circuito no influyen en el resultado.
- **Operadores frente a primitivas.** Las dos versiones del sumador de 1 bit dieron resultados idénticos en las 8 combinaciones. La de primitivas describe la estructura de la Figura 1; la de operadores es más corta y deja la estructura al sintetizador.
- **Tamaño.** Los diseños son pequeños: el más grande usa 31 de 6 272 elementos lógicos. El sistema de displays es el que más usa, por la conversión a BCD y los dos decodificadores.
- **Retardo.** El acarreo en serie hace que el retardo crezca con el número de bits. Con 4 bits no es un problema: el peor camino, con los pines incluidos, es de 17.9 ns (`top_caldera`).

## 9. Conclusiones

1. Describimos en Verilog todos los bloques de las dos partes del laboratorio y del reto, de forma modular: cada bloque se instancia en el siguiente.
2. Los cuatro testbenches recorren todas las combinaciones de entrada de sus módulos (1 792 vectores de prueba) y no encontraron errores. Los casos de la guía (7 − 5, 3 − 7, T < L, T = L, T > L y 15 + 15) dan el resultado esperado.
3. La prueba de mutaciones muestra que los testbenches detectan los errores típicos: acarreo mal calculado, falta del +1 del complemento a 2, decodificación equivocada o LED sin invertir.
4. El reto de la caldera queda resuelto con el sumador/restador, una NOR de 4 entradas, dos inversores y dos AND, sin comparadores dedicados.
5. Los tres proyectos compilan para la EP4CE6E22C8 sin errores; con los pines asignados generamos los `.sof` para programar la tarjeta.
6. Simular los módulos superiores, y no solo los bloques internos, nos dio la salida exacta de los LED y displays para cada caso (Tabla 12), con la inversión de los LED de la tarjeta incluida.
7. **Lo que aprendimos.** Entendimos que el acarreo de salida de una resta ya es un comparador, y que eso permite resolver la caldera y el signo sin bloques nuevos. También entendimos el valor de simular antes de ir a la tarjeta: con 1 792 vectores revisados automáticamente, al pasar a la tarjeta cualquier diferencia apuntaría al montaje o a los pines, no a la lógica. Y aprendimos a desconfiar de un PASS: solo después de ver que los testbenches fallan con errores introducidos a propósito tuvimos confianza en ellos.

## 10. Referencias

1. Guía del Laboratorio 2, Electrónica Digital I: *Lab 02: Sumador de 1 bit, sumador de 4 bits y sumador/restador* (primera parte, con el reto de la caldera) y *Lab 02 – Segunda parte: visualización de resultados en displays de 7 segmentos* (repositorio del curso, carpeta `Labs/`).
2. Guía *Tutorial de implementación en la FPGA Cyclone IV usando Quartus Prime Lite* (repositorio del curso, `Labs/Lab_2_primera_parte/proyectoQuartus.md`).
3. Waveshare, *CoreEP4CE6*: esquema de la tarjeta y archivo de asignación de pines `EP4CE6-pin-conf.txt`.
4. Intel, *Quartus Prime Lite Edition* 25.1std, reportes de compilación de los tres proyectos.
5. Icarus Verilog 12.0, simulador de código abierto (S. Williams y colaboradores).

## Anexo A. Archivos de la entrega

| Carpeta o archivo | Contenido |
|---|---|
| `codigo/src/` | Los 11 módulos Verilog |
| `codigo/tb/` | Los 4 testbenches |
| `codigo/quartus/` | Los 3 archivos `.qsf` (dispositivo, fuentes y pines) |
| `codigo/run_all.sh` | Simulación (`sim`) y compilación (`build`); se detiene si algo falla |
| `diagramas_pdf/` | Diagramas y formas de onda en PDF, y el script que generó los diagramas |
| `imagenes/` | Las mismas figuras en PNG, las que se ven en este informe |
| `evidencias/simulacion/` | Salida de cada testbench (`.log`), registro de compilación con `-Wall`, formas de onda completas (`.vcd`) y prueba de mutaciones |
| `evidencias/quartus/` | Reportes de compilación, mensajes (`flow.log`), asignación de pines (`.pin`), archivos de programación (`.sof`) y retardo máximo |

## Anexo B. Testbenches

```verilog
`timescale 1ns/1ps
// Testbench exhaustivo: sum1bit, sum1bit_prim, sum4bit y addsub4
module tb_sum;
    reg  [3:0] A, B;
    reg        Ci, Sel;
    wire       so_a, co_a, so_p, co_p;
    wire [3:0] S4, AS;
    wire       C4, CAS;
    integer i, j, k, errores;
    reg [4:0] esp;

    sum1bit      d1 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(so_a), .Co(co_a));
    sum1bit_prim d2 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(so_p), .Co(co_p));
    sum4bit      d3 (.A(A), .B(B), .Ci(Ci), .So(S4), .Co(C4));
    addsub4      d4 (.A(A), .B(B), .Sel(Sel), .So(AS), .Co(CAS));

    initial begin
        $dumpfile("tb_sum.vcd");
        $dumpvars(0, tb_sum);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; Ci = k; Sel = k;
                #5;
                // 1 bit
                esp = A[0] + B[0] + Ci;
                if ({co_a, so_a} !== esp[1:0] || {co_p, so_p} !== esp[1:0]) begin
                    errores = errores + 1;
                    $display("ERROR 1bit A=%b B=%b Ci=%b -> a:%b%b p:%b%b", A[0], B[0], Ci, co_a, so_a, co_p, so_p);
                end
                // 4 bits
                esp = A + B + Ci;
                if ({C4, S4} !== esp) begin
                    errores = errores + 1;
                    $display("ERROR 4bit A=%0d B=%0d Ci=%b -> %b%b", A, B, Ci, C4, S4);
                end
                // suma/resta
                esp = Sel ? ({1'b0, A} + {1'b0, ~B} + 5'd1) : ({1'b0, A} + {1'b0, B});
                if ({CAS, AS} !== esp) begin
                    errores = errores + 1;
                    $display("ERROR addsub A=%0d B=%0d Sel=%b -> %b%b", A, B, Sel, CAS, AS);
                end
            end
        // casos del enunciado: 7-5=2 ; 3-7 = 1100 (-4)
        A = 7; B = 5; Sel = 1; #5;
        $display("7-5 = %0d (esperado 2) Co=%b", AS, CAS);
        if (AS !== 4'd2 || CAS !== 1'b1) errores = errores + 1;
        A = 3; B = 7; Sel = 1; #5;
        $display("3-7 = %b (esperado 1100) Co=%b", AS, CAS);
        if (AS !== 4'b1100 || CAS !== 1'b0) errores = errores + 1;

        if (errores == 0) $display("PASS tb_sum: 512 combinaciones sin errores");
        else              $display("FAIL tb_sum: %0d errores", errores);
        $finish;
    end
endmodule
```

```verilog
`timescale 1ns/1ps
// Testbench exhaustivo del reto de la caldera (Sel = 1)
module tb_caldera;
    reg  [3:0] T, L;
    wire       perfect, process, burn;
    integer i, j, errores;
    reg e_perfect, e_process, e_burn;

    caldera dut (.T(T), .L(L), .Sel(1'b1),
                 .PERFECT_LED(perfect), .PROCESS_LED(process), .BURN_LED(burn));

    initial begin
        $dumpfile("tb_caldera.vcd");
        $dumpvars(0, tb_caldera);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1) begin
            T = i; L = j; #5;
            e_process = (i < j);
            e_perfect = (i == j);
            e_burn    = (i > j);
            if ({perfect, process, burn} !== {e_perfect, e_process, e_burn}) begin
                errores = errores + 1;
                $display("ERROR T=%0d L=%0d -> PERFECT=%b PROCESS=%b BURN=%b", T, L, perfect, process, burn);
            end
          end
        // casos de validacion pedidos
        T = 4'd5;  L = 4'd9; #5; $display("T<L (5,9)  PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        T = 4'd9;  L = 4'd9; #5; $display("T=L (9,9)  PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        T = 4'd12; L = 4'd9; #5; $display("T>L (12,9) PERFECT=%b PROCESS=%b BURN=%b", perfect, process, burn);
        if (errores == 0) $display("PASS tb_caldera: 256 combinaciones sin errores");
        else              $display("FAIL tb_caldera: %0d errores", errores);
        $finish;
    end
endmodule
```

```verilog
`timescale 1ns/1ps
// Testbench exhaustivo de la Parte 2 (A +/- B en displays), catodo comun
module tb_display;
    reg  [3:0] A, B;
    reg        Op;
    wire [6:0] su, sd;
    wire       sg;
    integer i, j, k, errores, v, mg, dd, uu;
    reg [6:0] tabla [0:9];

    top_display #(.COMMON_ANODE(0)) dut (.A(A), .B(B), .Op(Op),
        .seg_unidades(su), .seg_decenas(sd), .seg_signo_g(sg));

    initial begin
        tabla[0]=7'b0111111; tabla[1]=7'b0000110; tabla[2]=7'b1011011; tabla[3]=7'b1001111;
        tabla[4]=7'b1100110; tabla[5]=7'b1101101; tabla[6]=7'b1111101; tabla[7]=7'b0000111;
        tabla[8]=7'b1111111; tabla[9]=7'b1101111;
        $dumpfile("tb_display.vcd");
        $dumpvars(0, tb_display);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; Op = k; #5;
                v  = k ? (i - j) : (i + j);
                mg = (v < 0) ? -v : v;
                dd = mg / 10; uu = mg % 10;
                if (su !== tabla[uu] || sd !== tabla[dd] || sg !== (v < 0)) begin
                    errores = errores + 1;
                    $display("ERROR A=%0d B=%0d Op=%0d esperado %0d -> u=%b d=%b s=%b", A, B, Op, v, su, sd, sg);
                end
            end
        A = 4'd15; B = 4'd15; Op = 0; #5; $display("15+15 -> dec=%b uni=%b signo=%b (esperado 30)", sd, su, sg);
        A = 4'd3;  B = 4'd7;  Op = 1; #5; $display("3-7   -> dec=%b uni=%b signo=%b (esperado -4)", sd, su, sg);
        if (errores == 0) $display("PASS tb_display: 512 combinaciones sin errores");
        else              $display("FAIL tb_display: %0d errores", errores);
        $finish;
    end
endmodule
```

```verilog
`timescale 1ns/1ps
// Testbench de los modulos top de la placa: inversion de los LED (activos en bajo)
// y version de anodo comun del sistema de displays. Exhaustivo y autoverificado.
module tb_tops;
    reg  [3:0] A, B;
    reg        S;
    wire [3:0] led_as;  wire co_as;     // top_addsub
    wire [2:0] led_cal;                 // top_caldera
    wire [6:0] u_cc, d_cc, u_ca, d_ca;  // top_display, catodo y anodo comun
    wire       g_cc, g_ca;
    integer i, j, k, errores;

    top_addsub  t1 (.A(A), .B(B), .Sel(S), .LED(led_as), .Co(co_as));
    top_caldera t2 (.T(A), .L(B), .Sel(1'b1), .LED(led_cal));
    top_display #(.COMMON_ANODE(0)) t3 (.A(A), .B(B), .Op(S), .seg_unidades(u_cc), .seg_decenas(d_cc), .seg_signo_g(g_cc));
    top_display #(.COMMON_ANODE(1)) t4 (.A(A), .B(B), .Op(S), .seg_unidades(u_ca), .seg_decenas(d_ca), .seg_signo_g(g_ca));

    reg [4:0] esp;
    initial begin
        $dumpfile("tb_tops.vcd");
        $dumpvars(0, tb_tops);
        errores = 0;
        for (i = 0; i < 16; i = i + 1)
          for (j = 0; j < 16; j = j + 1)
            for (k = 0; k < 2; k = k + 1) begin
                A = i; B = j; S = k; #5;
                // top_addsub: LED = ~So (activos en bajo), Co sin invertir
                esp = k ? ({1'b0, A} + {1'b0, ~B} + 5'd1) : ({1'b0, A} + {1'b0, B});
                if (led_as !== ~esp[3:0] || co_as !== esp[4]) begin
                    errores = errores + 1;
                    $display("ERROR top_addsub A=%0d B=%0d Sel=%0d LED=%b Co=%b", A, B, S, led_as, co_as);
                end
                // top_caldera: LED[0]=PROCESS, LED[1]=PERFECT, LED[2]=BURN, activos en bajo
                if (led_cal !== ~{(i > j), (i == j), (i < j)}) begin
                    errores = errores + 1;
                    $display("ERROR top_caldera T=%0d L=%0d LED=%b", A, B, led_cal);
                end
                // anodo comun = complemento exacto de catodo comun
                if (u_ca !== ~u_cc || d_ca !== ~d_cc || g_ca !== ~g_cc) begin
                    errores = errores + 1;
                    $display("ERROR anodo comun A=%0d B=%0d Op=%0d", A, B, S);
                end
            end
        if (errores == 0) $display("PASS tb_tops: 512 combinaciones sin errores");
        else              $display("FAIL tb_tops: %0d errores", errores);
        $finish;
    end
endmodule
```
