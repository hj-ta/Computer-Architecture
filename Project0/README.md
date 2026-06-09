# Project 0. Logisim-E Digital Logic and MU0 CPU

Logisim-E를 이용해 기본 디지털 논리 회로를 설계하고, 간단한 2-cycle CPU인 MU0를 구현한 과제이다.

MUX, Latch, D-Flip-Flop, 동기식 Up/Down Counter를 단계적으로 구성한 뒤, 이를 기반으로 MU0 CPU의 명령어 실행 흐름을 확인했다.

## Project Overview

이 과제는 컴퓨터 구조의 기본 구성 요소를 회로 수준에서 직접 구현하는 것을 목표로 한다.

주요 구현 범위는 다음과 같다.

```text
1. Transmission Gate 기반 MUX 구현
2. MUX 기반 Latch 구현
3. Latch 기반 D-Flip-Flop 구현
4. D-Flip-Flop과 Adder 기반 동기식 Up/Down Counter 구현
5. MU0 2-cycle CPU 구현 및 명령어 실행 분석
```

## Implemented Circuits

| 파일                 | 내용                              |
| ------------------ | ------------------------------- |
| `MUX.circ`         | Transmission Gate 기반 2:1 MUX 회로 |
| `Latch_mux.circ`   | MUX를 이용한 Latch 회로               |
| `Dff.circ`         | Latch를 이용한 D-Flip-Flop 회로       |
| `Syn_UpDownC.circ` | 동기식 Up/Down Counter 회로          |
| `MU0.circ`         | MU0 2-cycle CPU 회로              |
| `MU0_ram.txt`      | MU0 실행용 RAM 초기화 데이터             |
| `report.pdf`       | 회로 설계 과정 및 실행 결과 분석 보고서         |

## Digital Logic Components

### MUX

Transmission Gate를 이용해 2:1 MUX를 구현했다.

선택 신호 `S`에 따라 입력 `A` 또는 `B` 중 하나가 출력 `Z`로 전달되는 구조이다.

```text
S = 0 → A 선택
S = 1 → B 선택
```

## Latch

MUX의 피드백 구조를 이용해 1비트 데이터를 저장하는 Latch를 구현했다.

Enable 신호가 활성화되면 입력값이 출력으로 전달되고, Enable이 비활성화되면 이전 값을 유지한다.

```text
Enable = 1 → 입력값 반영
Enable = 0 → 이전 출력값 유지
```

## D-Flip-Flop

두 개의 Latch를 조합해 D-Flip-Flop을 구현했다.

클럭 상승 에지에서 입력 `D`가 출력 `Q`로 전달되며, 그 외 구간에서는 이전 값을 유지한다.

```text
CLK rising edge → D 값 저장
그 외 상태 → 이전 Q 값 유지
```

## Synchronous Up/Down Counter

D-Flip-Flop, Adder, MUX를 이용해 4비트 동기식 Up/Down Counter를 구현했다.

모든 비트가 같은 클럭 신호에 맞춰 동시에 업데이트되며, 제어 신호에 따라 증가 또는 감소한다.

```text
DownUp = 1 → Up Count
DownUp = 0 → Down Count
RESET = 1  → 0000 초기화
```

## MU0 2-Cycle CPU

MU0는 간단한 명령어 집합을 가진 2-cycle CPU이다.

각 명령어는 크게 두 단계로 처리된다.

```text
Fetch   → 메모리에서 명령어를 읽어 IR에 저장
Execute → opcode에 따라 ACC, PC, Memory 제어
```

## MU0 Instruction Set

| Opcode | Instruction | 동작                    |
| ------ | ----------- | --------------------- |
| `0000` | `LDA S`     | `ACC <- M[S]`         |
| `0001` | `STO S`     | `M[S] <- ACC`         |
| `0010` | `ADD S`     | `ACC <- ACC + M[S]`   |
| `0011` | `SUB S`     | `ACC <- ACC - M[S]`   |
| `0100` | `JMP S`     | `PC <- S`             |
| `0101` | `JGE S`     | `PC <- S if ACC >= 0` |
| `0110` | `JNE S`     | `PC <- S if ACC != 0` |
| `0111` | `STP`       | Halt                  |

## MU0 Execution Flow

`MU0_ram.txt`에 저장된 명령어를 기반으로 MU0 회로를 실행했다.

실행 과정에서 다음 동작을 확인했다.

```text
- PC 값을 이용한 명령어 Fetch
- IR에 명령어 저장
- opcode 해석
- ACC 연산 수행
- 메모리 읽기/쓰기
- 조건 분기 처리
- STP 명령어를 통한 CPU 정지
```

## Key Points

### 1. 기본 논리 회로에서 CPU 구조로 확장

MUX, Latch, D-FF, Counter를 각각 따로 구현한 뒤, 이를 CPU 구성 요소의 관점에서 이해했다.

### 2. Fetch / Execute 구조 확인

MU0는 하나의 명령어를 Fetch와 Execute 단계로 나누어 처리한다.
이를 통해 PC, IR, ACC, Memory가 명령어 실행 과정에서 어떤 역할을 하는지 확인했다.

### 3. 제어 신호의 중요성 확인

명령어마다 필요한 데이터 경로가 다르기 때문에, opcode에 따라 적절한 제어 신호가 생성되어야 한다.
이번 과제에서는 클럭을 직접 진행시키며 각 제어 신호가 회로 동작에 미치는 영향을 확인했다.

## File Structure

```text
Project00/
├── README.md
├── MUX.circ
├── Latch_mux.circ
├── Dff.circ
├── Syn_UpDownC.circ
├── MU0.circ
├── MU0_ram.txt
└── report.pdf
```

## How to Run

Logisim-E에서 각 `.circ` 파일을 열어 회로를 확인한다.

MU0 실행은 다음 순서로 진행한다.

```text
1. Logisim-E 실행
2. MU0.circ 열기
3. RAM에 MU0_ram.txt 로드
4. 클럭을 단계적으로 입력
5. PC, IR, ACC, Machine State 변화 확인
```

## Report

자세한 회로 캡처, 진리표, MU0 명령어 실행 과정은 `report.pdf`에 정리했다.

## Tech Stack

* Logisim-E
* Digital Logic Circuit
* MUX
* Latch
* D-Flip-Flop
* Synchronous Counter
* MU0 CPU
* CPU Datapath
* Control Signal

## Summary

이 과제는 컴퓨터 구조의 기본 회로를 직접 구성하고, 이를 바탕으로 간단한 CPU인 MU0를 구현한 과제이다.

단순한 논리 게이트 연결을 넘어, 명령어가 CPU 내부에서 Fetch되고 Execute되는 흐름을 회로 수준에서 확인했다.
이를 통해 PC, IR, ACC, Memory, 제어 신호가 CPU 동작에서 어떤 역할을 하는지 이해할 수 있었다.
