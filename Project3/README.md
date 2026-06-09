# Project 03. Pipeline Hazard Analysis and Forwarding

MIPS 5-stage 파이프라인(Pipeline) CPU에서 발생하는 해저드(Hazard)를 분석하고, NOP 삽입과 포워딩(Forwarding)을 적용해 실행 사이클을 줄인 과제이다.

정렬 프로그램을 대상으로 명령어 간 데이터 의존성, 분기 의존성, load-use 상황을 분석하고, 파이프라인 실행 결과를 시뮬레이션으로 검증했다.

## Project Overview

이 프로젝트의 목표는 파이프라인 CPU에서 발생하는 해저드를 이해하고, 명령어 실행 순서와 포워딩 제어를 조정해 성능을 개선하는 것이다.

주요 작업은 다음과 같다.

```text
1. 정렬 프로그램의 명령어 의존성 분석
2. RAW 데이터 해저드 확인
3. Branch 명령어로 인한 제어 해저드 확인
4. NOP 삽입을 통한 소프트웨어적 stall 처리
5. M_TEXT_FWD.txt를 이용한 ALU 포워딩 적용
6. 포워딩 전후 cycle 수 비교
```

## Pipeline Structure

기준이 되는 CPU는 일반적인 5-stage MIPS 파이프라인 구조이다.

```text
IF  → Instruction Fetch
ID  → Instruction Decode / Register Read
EX  → ALU Execute
MEM → Memory Access
WB  → Write Back
```

파이프라인 구조에서는 여러 명령어가 동시에 서로 다른 stage에서 실행된다.
이 때문에 아직 계산이 끝나지 않은 값을 다음 명령어가 사용하려 할 때 해저드가 발생한다.

## Hazard Types

| 종류                | 의미                             | 처리 방식                          |
| ----------------- | ------------------------------ | ------------------------------ |
| Structural Hazard | 여러 명령어가 같은 하드웨어 자원을 동시에 요구     | Instruction/Data memory 분리로 회피 |
| Data Hazard       | 이전 명령어의 결과를 다음 명령어가 바로 사용      | NOP 삽입 또는 Forwarding           |
| Control Hazard    | Branch/Jump로 인해 다음 PC가 확정되지 않음 | Branch delay slot, NOP 삽입      |

## Hazard Handling Strategy

### 1. NOP Insertion

포워딩이 없는 경우, 이전 명령어의 결과가 WB 단계까지 반영될 때까지 기다려야 한다.

일반적인 RAW 해저드는 다음과 같이 처리했다.

```text
producer instruction
nop
nop
nop
consumer instruction
```

특히 branch 명령어는 ID 단계에서 레지스터 값을 비교하므로, ALU 포워딩만으로 해결할 수 없다.
따라서 `slt → beq`, `sub → bltz`, `srl → blez` 같은 구간은 NOP를 유지했다.

### 2. Forwarding

일부 ALU 연산 결과는 레지스터 파일에 쓰이기 전에 다음 ALU 입력으로 직접 전달할 수 있다.

`M_TEXT_FWD.txt`는 각 명령어 주소에 대해 ALU 입력 A/B의 forwarding source를 지정한다.

```text
00 → Register file value
01 → ALU output from MM stage
10 → Writeback data from WB stage
```

이를 통해 일부 ALU-to-ALU 의존성에서 NOP를 줄일 수 있다.

## Key Files

| 파일               | 역할                                 |
| ---------------- | ---------------------------------- |
| `shell_sort.asm` | 해저드 분석 및 NOP 조정 대상 정렬 어셈블리 코드      |
| `M_TEXT_SEG.txt` | 시뮬레이터에서 실행할 machine code           |
| `M_TEXT_FWD.txt` | 명령어별 ALU forwarding control signal |
| `M_DATA_SEG.txt` | 정렬 대상 데이터 메모리                      |
| `report.pdf`     | 해저드 분석, 파형 분석, cycle 수 비교 보고서      |

## Implementation Details

### shell_sort.asm

정렬 프로그램의 어셈블리 코드이다.

주요 흐름은 다음과 같다.

```text
1. 배열 base 주소 설정
2. 배열 크기 설정
3. outer loop / inner loop 구성
4. 메모리에서 비교 대상 로드
5. slt, beq, bltz 등을 이용한 조건 판단
6. sw 명령어로 값 저장
7. loop 반복
```

명령어 사이의 의존성을 고려해 필요한 위치에 NOP를 삽입했다.

### M_TEXT_SEG.txt

`shell_sort.asm`을 기반으로 작성한 machine code이다.

파이프라인 시뮬레이터는 이 파일의 명령어를 순서대로 읽어 실행한다.

### M_TEXT_FWD.txt

포워딩 제어 신호를 저장하는 파일이다.

각 줄은 `M_TEXT_SEG.txt`의 명령어 주소와 대응되며, 해당 명령어의 ALU 입력에 어떤 값을 전달할지 결정한다.

```text
FWD_ALU_Ai_FWD_ALU_Bi
```

예시:

```text
00_00 → forwarding 없음
00_01 → ALU B 입력을 MM stage ALU 결과에서 forwarding
00_10 → ALU B 입력을 WB stage writeback data에서 forwarding
```

### M_DATA_SEG.txt

정렬 대상 데이터가 저장된 메모리 초기값이다.

시뮬레이션에서 `lw`, `sw` 명령어를 통해 해당 데이터를 읽고 쓰며, 정렬 루프의 동작을 검증한다.

## Simulation Result

| 버전                 | 처리 방식                | Cycle 수 |
| ------------------ | -------------------- | ------: |
| Without Forwarding | NOP 중심으로 해저드 회피      |    3329 |
| With Forwarding    | 초반 ALU forwarding 적용 |    3326 |

초반부의 단순 ALU 의존성 구간에서 NOP 3개를 제거하여 cycle 수를 줄였다.

다만 모든 NOP를 제거한 것은 아니다.
branch 명령어는 ID 단계에서 레지스터 값을 사용하므로 ALU forwarding으로 해결되지 않는다.
또한 load-use hazard는 forwarding을 적용하더라도 일정 stall이 필요하다.

## Analysis Summary

### 일반 RAW Hazard

이전 ALU 결과를 다음 ALU 명령어가 사용하는 경우 발생한다.

```text
addi $3, $0, 16
add  $4, $0, $3
```

포워딩이 없으면 NOP가 필요하지만, ALU forwarding이 가능하면 일부 stall을 줄일 수 있다.

### Load-Use Hazard

`lw` 명령어로 읽은 값을 바로 다음 명령어가 사용하는 경우 발생한다.

```text
lw  $7, 0($6)
slt $1, $7, $11
```

메모리에서 읽은 값은 바로 EX 단계에서 사용할 수 없기 때문에, forwarding만으로 완전히 제거하기 어렵다.

### Branch Dependency

branch 명령어는 ID 단계에서 레지스터 값을 비교한다.

```text
slt $1, $7, $11
beq $1, $0, L4
```

이 경우 ALU forwarding으로 해결할 수 없으므로 NOP를 유지해야 한다.

## File Structure

```text
Project03/
├── README.md
├── shell_sort.asm
├── M_TEXT_SEG.txt
├── M_TEXT_FWD.txt
├── M_DATA_SEG.txt
└── report.pdf
```

## Execution Note

일부 실행 파일, 테스트벤치, 파형 파일은 수업에서 제공된 환경을 사용했다.

공개 저장소에는 직접 작성하거나 수정한 어셈블리 코드, machine code, forwarding control file, data memory, 보고서만 포함한다.
제공된 시뮬레이터 바이너리와 실행 스크립트는 포함하지 않는다.

## Report

해저드 유형별 분석, NOP 삽입 이유, 포워딩 적용 위치, 파형 분석, cycle 수 비교는 `report.pdf`에 정리했다.

## Tech Stack

* MIPS
* 5-stage Pipeline CPU
* Pipeline Hazard
* RAW Dependency
* Control Hazard
* Load-use Hazard
* Forwarding
* Assembly
* GTKWave
* Verilog Simulation

## Summary

이 과제는 파이프라인 CPU에서 명령어가 겹쳐 실행될 때 발생하는 해저드를 직접 분석한 과제이다.

NOP 삽입을 통해 안전한 실행을 보장하고, 일부 구간에는 ALU forwarding을 적용해 cycle 수를 줄였다.
이를 통해 파이프라인 성능 향상은 단순히 명령어를 빠르게 실행하는 문제가 아니라, 데이터 의존성과 제어 흐름을 정확히 이해하고 조정하는 문제임을 확인했다.
