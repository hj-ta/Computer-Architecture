# Project 02. Multi-Cycle MIPS Instruction Implementation

멀티사이클(Multi-Cycle) MIPS CPU에서 10개의 명령어를 추가 구현한 과제이다.

단일 사이클(Single-Cycle) 구조와 달리, 명령어 실행을 여러 상태로 나누고 각 상태마다 필요한 제어 신호를 마이크로코드(Microcode)로 정의했다.

## Project Overview

이 프로젝트의 목표는 멀티사이클 MIPS CPU에서 새로운 명령어가 올바른 상태 흐름과 제어 신호를 통해 실행되도록 구현하는 것이다.

멀티사이클 CPU는 하나의 명령어를 여러 단계로 나누어 처리한다.

```text
Fetch
→ Decode
→ Execute
→ Memory Access
→ Write Back
```

각 명령어는 공통으로 `Fetch`, `Decode` 단계를 거친 뒤, 명령어 종류에 따라 서로 다른 실행 상태로 분기한다.

## Implemented Instructions

| Type   | Instructions                        |
| ------ | ----------------------------------- |
| R-type | `AND`, `NOR`, `SLTU`, `SRL`, `JALR` |
| I-type | `ADDI`, `SH`, `LB`, `BNE`, `BGEZ`   |

## Key Files

| 파일               | 역할                                    |
| ---------------- | ------------------------------------- |
| `ROM_DISP.txt`   | opcode/function code에 따라 시작 FSM 상태 지정 |
| `ROM_MICRO.txt`  | 각 FSM 상태에서 사용할 제어 신호 정의               |
| `M_TEXT_SEG.txt` | 테스트용 명령어 메모리                          |
| `M_DATA_SEG.txt` | 데이터 메모리 초기값                           |
| `report.pdf`     | 명령어별 FSM 흐름, 제어 신호, 시뮬레이션 결과 분석       |

## Implementation

### 1. ROM_DISP

`ROM_DISP.txt`는 명령어를 해석한 뒤 어느 FSM 상태에서 실행을 시작할지 결정하는 역할을 한다.

R-type 명령어는 function code를 기준으로, I-type 명령어는 opcode를 기준으로 분기한다.

```text
AND  → AND Execution 상태
NOR  → NOR Execution 상태
ADDI → ADDI Execution 상태
SLTU → SLTU Execution 상태
SRL  → SRL Execution 상태
SH   → SH Execution 상태
LB   → LB Execution 상태
BNE  → BNE Branch 상태
BGEZ → BGEZ Branch 상태
JALR → JALR 상태
```

## 2. ROM_MICRO

`ROM_MICRO.txt`는 각 FSM 상태에서 필요한 제어 비트를 정의한다.

명령어별로 필요한 동작을 여러 상태로 나누어 구성했다.

```text
R-type 연산     → Execute → Write Back
ADDI           → Execute → Write Back
LB             → Address Calculation → Memory Read → Write Back
SH             → Address Calculation → Memory Write
BNE / BGEZ     → Branch Decision
JALR           → Link Register Update → PC Update
```

## 3. M_TEXT_SEG / M_DATA_SEG

`M_TEXT_SEG.txt`에는 명령어 검증을 위한 테스트 코드가 들어 있다.

초기에는 `lui`, `ori`를 이용해 레지스터에 값을 설정하고, 이후 구현한 명령어를 실행한다.

```text
$3 = 0x12345678
$5 = 0x11223344
```

`M_DATA_SEG.txt`는 `LB`, `SH`처럼 메모리 접근이 필요한 명령어를 검증하기 위한 데이터 영역이다.

## Instruction Summary

| 명령어    | 기능                      |
| ------ | ----------------------- |
| `AND`  | 두 레지스터 값을 비트 단위 AND 연산  |
| `NOR`  | 두 레지스터 값을 OR 연산 후 반전    |
| `ADDI` | 레지스터 값과 즉시값을 더함         |
| `SLTU` | 부호 없는 비교 후 결과 저장        |
| `SRL`  | 논리적 오른쪽 시프트 수행          |
| `SH`   | 하위 16비트를 메모리에 저장        |
| `LB`   | 메모리에서 1바이트를 읽어 레지스터에 저장 |
| `BNE`  | 두 레지스터 값이 다르면 분기        |
| `BGEZ` | 레지스터 값이 0 이상이면 분기       |
| `JALR` | 복귀 주소 저장 후 레지스터 주소로 점프  |

## Single-Cycle vs Multi-Cycle

| 구분    | Single-Cycle         | Multi-Cycle          |
| ----- | -------------------- | -------------------- |
| 실행 방식 | 한 명령어를 한 클럭에 처리      | 한 명령어를 여러 상태로 나누어 처리 |
| 제어 방식 | 명령어별 고정 제어 신호        | FSM 기반 상태별 제어 신호     |
| 장점    | 구조가 단순함              | 자원 재사용 가능            |
| 단점    | 가장 느린 명령어 기준으로 클럭 결정 | 상태 설계와 제어 신호 관리가 복잡함 |

## Verification

각 명령어는 다음 방식으로 검증했다.

```text
1. ROM_DISP에서 올바른 시작 상태로 이동하는지 확인
2. ROM_MICRO에서 상태별 제어 신호가 맞는지 확인
3. 레지스터 결과와 메모리 결과 확인
4. GTKWave 파형으로 ALU 결과, 메모리 접근, 분기 흐름 확인
```

예시 검증 결과:

```text
AND  : 0x12345678 & 0x11223344 = 0x10201240
NOR  : ~(0x12345678 | 0x11223344) = 0xECC98883
ADDI : 0x12345678 + 3 = 0x1234567B
SRL  : 0x12340000 >> 3 = 0x02468000
```

## File Structure

```text
Project02/
├── README.md
├── ROM_DISP.txt
├── ROM_MICRO.txt
├── M_TEXT_SEG.txt
├── M_DATA_SEG.txt
└── report.pdf
```

## Execution Note

일부 실행 파일과 테스트벤치는 수업에서 제공된 환경을 사용했다.

공개 저장소에는 직접 수정한 마이크로코드, 명령어 메모리, 데이터 메모리, 보고서만 포함한다.
제공된 시뮬레이터 바이너리와 실행 스크립트는 포함하지 않는다.

## Report

명령어별 FSM 상태 흐름, 제어 신호 설정, 파형 분석은 `report.pdf`에 정리했다.

## Tech Stack

* MIPS
* Multi-Cycle CPU
* FSM
* Microcode
* ROM-based Control Unit
* Instruction Decoding
* ALU Control
* Memory Access
* GTKWave
* Verilog Simulation

## Summary

이 과제는 멀티사이클 MIPS CPU에서 명령어별 FSM 상태와 마이크로코드 제어 신호를 직접 설계한 과제이다.

단일 사이클 방식과 달리 명령어 실행을 여러 단계로 나누어 처리하면서, 각 상태에서 필요한 데이터 경로와 제어 신호를 구체적으로 이해할 수 있었다.
