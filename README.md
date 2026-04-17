# LUT-Optimized 4×4 Signed Multiplier Design for Efficient Systolic Array-Based DNN Accelerators


An area optimized **signed 4×4 multiplier** optimized for Xilinx 7-Series FPGAs, built entirely from **LUT6/LUT6_2** primitives and **CARRY4** fast-carry chains. This design achieves minimal resource usage (12 LUTs + 2 CARRY4) while maintaining single-cycle combinational latency, making it ideal for DSP-intensive and resource-constrained FPGA applications.

---

## ✨ Key Features

| Feature | Detail |
|---|---|
| **Architecture** | LUT-based with Baugh–Wooley signed correction |
| **Operands** | 4-bit signed × 4-bit signed → 8-bit signed product |
| **Resources** | 12 LUTs (LUT6 / LUT6_2) + 2 CARRY4 primitives |
| **Latency** | Purely combinational (single-cycle with I/O wrapper) |
| **Target** | Xilinx 7-Series FPGAs (Artix-7, Kintex-7, Virtex-7, Zynq-7000) |
| **Verification** | Exhaustively verified across all 256 signed input combinations |

---

## 📁 Repository Structure

```
LUT_based_4X4_Multiplier/
├── RTL/
│   ├── Proposed_LUT.v              # Core multiplier: 11 LUTs + 2 CARRY4 (the LUT N° come from Negating Carry input)
│   └── signed_LUT_based_wrap.v     # Clocked I/O wrapper for synthesis
├── Python_simulation/
│   └── LUT_based_Signed_4x4_Multiplier.ipynb  # Behavioral simulation & verification
└── README.md
```

---

## 🏗️ Architecture Overview

The multiplier follows a **Baugh–Wooley** scheme for signed multiplication, with all partial-product reduction and correction logic mapped directly to FPGA primitives:

```
Inputs A[3:0], B[3:0]  (signed, two's complement)
            │
     ┌──────┴──────┐
     │  11 × LUT6  │   Partial products, propagate/generate signals
     │  (LUT6_2)   │   Pre-computed via 64-bit INIT constants
     └──────┬──────┘
            │
     ┌──────┴──────┐
     │  CARRY4 #1  │   Main accumulation chain (CI = P2_carry)
     │  (Main)     │   → P3, P4_pre, P5_pre, P6_pre, P7_pre
     └──────┬──────┘
            │
     ┌──────┴──────┐
     │  CARRY4 #2  │   Baugh–Wooley correction: add 4'b1001
     │ (Correction)│   → P4, P5, P6, P7 (final)
     └──────┬──────┘
            │
     Output P[7:0]  (signed, two's complement)
```

### LUT Mapping Summary

| LUT Instance | Primitive | Inputs | Outputs |
|---|---|---|---|
| LUT-1 | LUT6_2 | a0, b1, b0, a1 | P0 (O5), P1 (O6) |
| LUT-2 | LUT6 | a2, b0, a0, b1, a1, b2 | P2 |
| LUT-3 | LUT6 | b2, a2, b0, a0, b1, a1 | P2_carry |
| LUT-4 | LUT6 | a1, b2, a2, a0, b1, b0 | P3_sum |
| LUT-5 | LUT6 | b3, a1, b1, a3, b2, a2 | P4_sum |
| LUT-6 | LUT6_2 | b3, a0, P3_s, a3, b0 | Prop0 (O5), Gen0 (O6) |
| LUT-7 | LUT6_2 | b0, P3_s, a3, P4_s | Prop1 (O5), Gen1 (O6) |
| LUT-8 | LUT6 | a2, b1, b3, a1, b2, a3 | Prop2 |
| LUT-9 | LUT6 | a2, b1, b3, a1, b2, a3 | Gen2 |
| LUT-10 | LUT6 | b2, b1, a3, a1, a2, b3 | Prop3 |
| LUT-11 | LUT6 | a2, b1, b2, a1, b3, a3 | Gen3 |

---

## 🔧 RTL Design

### `Proposed_LUT.v` — Core Multiplier

The core module instantiates Xilinx `LUT6`, `LUT6_2`, and `CARRY4` primitives directly, with pre-computed 64-bit INIT constants encoding the Boolean functions for each LUT. This ensures **exact placement** on the FPGA fabric with no synthesis ambiguity.

```verilog
module Proposed_LUT(
    input  wire [3:0] A,   // 4-bit signed multiplicand
    input  wire [3:0] B,   // 4-bit signed multiplier
    output wire [7:0] P    // 8-bit signed product
);
```

### `signed_LUT_based_wrap.v` — Clocked Wrapper

A parameterized top-level wrapper that registers inputs and outputs for synthesis timing closure and I/O constraint mapping:

```verilog
module signed_LUT_based_wrap #(
    parameter N = 4,
    parameter M = 4
)(
    input  wire             topclk,
    input  wire [N-1:0]     topa,
    input  wire [M-1:0]     topb,
    output reg  [N+M-1:0]   topp
);
```

---

## 🐍 Python Simulation & Verification

The Jupyter notebook (`Python_simulation/LUT_based_Signed_4x4_Multiplier.ipynb`) provides two independent verification paths:

### 1. Equation-Based Reference
- Implements the Baugh–Wooley signed multiplier using **direct Boolean equations**.
- Serves as a golden reference for cross-validation.

### 2. Primitive-Level Behavioral Model
- Behavioral Python models for `LUT6` (with INIT-based truth-table lookup) and `CARRY4` (mux-chain carry logic).
- Constructs the full multiplier from these models using the **same INIT constants** as the RTL.
- Enables bit-exact verification without requiring an HDL simulator.

### Running the Verification

```bash
cd Python_simulation
jupyter notebook LUT_based_Signed_4x4_Multiplier.ipynb
```

Both implementations are **exhaustively tested** over all 256 signed input pairs (A, B ∈ [−8, 7]):

```
OK: exhaustive test passed for all a,b in [-8..7].
```

---

## 🚀 Getting Started

### Prerequisites

- **RTL Synthesis**: Xilinx Vivado 
- **Python Simulation**: Python 3.8+ with Jupyter Notebook

### Synthesis (Vivado)

1. Create a new Vivado project targeting a 7-Series FPGA (e.g., `xc7a35t`).
2. Add both Verilog source files from the `RTL/` directory.
3. Set `signed_LUT_based_wrap` as the top module.
4. Run Synthesis → Implementation → Generate Bitstream.

### Simulation

```bash
# Install Jupyter if not already available
pip install notebook

# Launch the verification notebook
cd Python_simulation
jupyter notebook LUT_based_Signed_4x4_Multiplier.ipynb
```

---

## 📊 Resource Utilization

| Resource | Count |
|---|---|
| LUTs | 12 |
| CARRY4 | 2 |
| Flip-Flops | 16 (wrapper I/O registers only) |
| DSP Blocks | 0 |
| BRAM | 0 |

> **Note:** The core multiplier is purely combinational. Flip-flops are used only in the `signed_LUT_based_wrap` I/O wrapper for timing closure.

---

## 📄 License

This project is provided for academic and research purposes. Please cite appropriately if used in publications or derivative work.

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome. Feel free to open an issue or submit a pull request.

---

## 📬 Contact
Email : ayoub.fellouh@etu.cyu.fr

