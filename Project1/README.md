# Project 01. Single-Cycle MIPS Instruction Implementation

단일 사이클(Single-Cycle) MIPS CPU에서 10개의 명령어를 추가 구현하고, 제어 신호와 실행 결과를 검증한 과제이다.

기존 CPU 구조를 직접 수정하기보다, 명령어 디코딩 조건과 제어 신호를 정의하는 PLA 파일을 수정하여 명령어 동작을 구현했다.

## Project Overview

이 프로젝트의 목표는 단일 사이클 MIPS 프로세서에서 새로운 명령어가 올바른 데이터 경로(Data Path)와 제어 신호(Control Signal)를 통해 실행되도록 만드는 것이다.

각 명령어는 하나의 클럭 사이클 안에서 다음 과정을 모두 수행한다.

```text
Instruction Fetch
→ Decode
→ Execute
→ Memory Access
→ Write Back
```

## Implemented Instructions

| Type   | Instructions                        |
| ------ | ----------------------------------- |
| R-type | `AND`, `NOR`, `SLTU`, `SRL`, `JALR` |
| I-type | `ADDI`, `SH`, `LB`, `BNE`, `BGEZ`   |

## Key Files

| 파일               | 역할                              |
| ---------------- | ------------------------------- |
| `PLA_AND.txt`    | opcode/function 기반 명령어 인식 조건 정의 |
| `PLA_OR.txt`     | 각 명령어에 필요한 제어 신호 정의             |
| `M_TEXT_SEG.txt` | 테스트용 MIPS 명령어 메모리               |
| `reg_dump.txt`   | 시뮬레이션 후 레지스터 상태 출력              |
| `mem_dump.txt`   | 시뮬레이션 후 메모리 상태 출력               |
| `report.pdf`     | 명령어별 데이터 경로 및 결과 분석 보고서         |

## Implementation

### 1. PLA_AND

`PLA_AND.txt`에서는 명령어의 opcode와 function code를 기준으로 어떤 명령어인지 판별한다.

예를 들어 R-type 명령어는 opcode가 `000000`이고, function code를 통해 세부 연산을 구분한다.

```text
AND  → opcode 000000, function 100100
NOR  → opcode 000000, function 100111
SLTU → opcode 000000, function 101011
SRL  → opcode 000000, function 000010
JALR → opcode 000000, function 001001
```

I-type 명령어는 opcode를 기준으로 판별한다.

```text
ADDI → opcode 001000
SH   → opcode 101001
LB   → opcode 100000
BNE  → opcode 000110
BGEZ → opcode 000001
```

## 2. PLA_OR

`PLA_OR.txt`에서는 명령어 실행에 필요한 제어 신호를 정의한다.

주요 제어 신호는 다음과 같다.

```text
RegDst     : 목적 레지스터 선택
RegWrite   : 레지스터 쓰기 여부
SEUmode    : 즉시값 확장 방식
ALUSrcB    : ALU 두 번째 입력 선택
ALUOp      : ALU 연산 종류
DataWidth  : 메모리 접근 단위
MemWrite   : 메모리 쓰기 여부
MemtoReg   : 레지스터에 저장할 데이터 선택
Branch     : 분기 제어
Jump       : 점프 제어
```

각 명령어의 동작에 맞게 위 제어 신호를 설정하여 데이터 경로가 올바르게 동작하도록 구성했다.

## 3. M_TEXT_SEG

`M_TEXT_SEG.txt`에는 명령어 검증을 위한 테스트 코드가 들어 있다.

초기에는 `lui`, `ori`를 이용해 레지스터에 테스트 값을 설정하고, 이후 구현한 명령어를 실행한다.

테스트에 사용한 주요 값은 다음과 같다.

```text
$3 = 0x12345678
$5 = 0x11223344
```

이 값을 기반으로 산술 연산, 논리 연산, 메모리 접근, 분기 및 점프 명령어를 검증했다.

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

## Verification

명령어 실행 결과는 다음 방식으로 확인했다.

```text
1. GTKWave 파형 확인
2. reg_dump.txt 레지스터 결과 확인
3. mem_dump.txt 메모리 결과 확인
```

예를 들어 `ADDI` 명령어는 레지스터 값 `0x12345678`에 즉시값 `3`을 더해 `0x1234567B`가 나오는지 확인했다.

`SRL` 명령어는 `0x12340000`을 오른쪽으로 3비트 이동하여 `0x02468000`이 출력되는지 검증했다.

`SH`, `LB` 명령어는 메모리 접근 주소와 저장/로드되는 데이터 폭이 올바른지 확인했다.

## File Structure

```text
Project01/
├── README.md
├── PLA_AND.txt
├── PLA_OR.txt
├── M_TEXT_SEG.txt
├── reg_dump.txt
├── mem_dump.txt
└── report.pdf
```

## Execution Note

일부 실행 파일과 테스트벤치는 수업에서 제공된 환경을 사용했다.

공개 저장소에는 직접 수정한 구현 파일과 결과 확인 파일만 포함한다.
제공된 시뮬레이터 바이너리, 실행 스크립트, 파형 파일은 저장소에 포함하지 않는다.

## Report

명령어별 제어 신호, 데이터 경로, 파형 분석은 `report.pdf`에 정리했다.

## Tech Stack

* MIPS
* Single-Cycle CPU
* PLA-based Control Unit
* Instruction Decoding
* ALU Control
* Data Path Analysis
* GTKWave
* Verilog Simulation

## Summary

이 과제는 단일 사이클 MIPS CPU에서 새로운 명령어를 실행하기 위해 명령어 디코딩 조건과 제어 신호를 직접 구성한 과제이다.

산술·논리 연산, 메모리 접근, 분기, 점프 명령어를 구현하면서 MIPS 명령어가 CPU 내부 데이터 경로와 제어 신호를 통해 어떻게 실행되는지 확인했다.
