# Computer Architecture

컴퓨터구조 수업에서 진행한 프로젝트와 교재 연습문제 풀이를 정리한 저장소이다.

디지털 논리 회로부터 MIPS CPU 구조, 파이프라인 해저드, 캐시 성능 분석까지 컴퓨터 구조의 주요 개념을 단계적으로 구현하고 실험했다.

## Projects

| 구분         | 주제                      | 핵심 내용                               |
| ---------- | ----------------------- | ----------------------------------- |
| Project 00 | Digital Logic & MU0 CPU | Logisim-E 기반 기본 회로와 MU0 CPU 구현      |
| Project 01 | Single-Cycle MIPS       | 단일 사이클 MIPS CPU 명령어 10개 구현          |
| Project 02 | Multi-Cycle MIPS        | FSM과 Microcode 기반 MIPS 명령어 구현       |
| Project 03 | Pipeline Hazard         | 파이프라인 해저드 분석, NOP 삽입, Forwarding 적용 |
| Project 04 | Cache Analysis          | 캐시 구조별 miss rate와 AMAT 분석           |
| Homework   | Textbook Exercises      | 교재 연습문제 풀이     |

## Project 00. Digital Logic and MU0 CPU

Logisim-E를 이용해 기본 디지털 논리 회로를 설계하고, 간단한 2-cycle CPU인 MU0를 구현한 과제이다.

### 주요 내용

* Transmission Gate 기반 MUX 구현
* MUX 기반 Latch 구현
* Latch 기반 D-Flip-Flop 구현
* 동기식 Up/Down Counter 구현
* MU0 CPU 명령어 실행 흐름 분석

### 핵심 정리

기본 논리 회로가 CPU 내부 구성 요소로 확장되는 과정을 확인했다.
PC, IR, ACC, Memory, 제어 신호가 명령어 실행 과정에서 어떤 역할을 하는지 회로 수준에서 분석했다.

## Project 01. Single-Cycle MIPS Instruction Implementation

단일 사이클 MIPS CPU에서 10개의 명령어를 추가 구현한 과제이다.

### 구현 명령어

```text
AND, NOR, ADDI, SLTU, SRL, SH, LB, BNE, BGEZ, JALR
```

### 주요 내용

* `PLA_AND.txt`에서 명령어 디코딩 조건 정의
* `PLA_OR.txt`에서 제어 신호 설정
* `M_TEXT_SEG.txt`로 테스트 명령어 구성
* 레지스터/메모리 덤프로 실행 결과 검증

### 핵심 정리

각 명령어가 단일 클럭 안에서 Instruction Fetch, Decode, Execute, Memory Access, Write Back을 모두 수행하도록 제어 신호를 구성했다.

## Project 02. Multi-Cycle MIPS Instruction Implementation

멀티사이클 MIPS CPU에서 동일한 10개 명령어를 FSM과 Microcode 방식으로 구현한 과제이다.

### 주요 내용

* `ROM_DISP.txt`로 명령어별 시작 FSM 상태 지정
* `ROM_MICRO.txt`로 상태별 제어 신호 정의
* R-type, I-type, Branch, Jump 명령어 상태 흐름 설계
* 명령어별 실행 단계와 파형 결과 분석

### 핵심 정리

단일 사이클 방식과 달리 명령어 실행을 여러 상태로 나누어 처리했다.
Fetch, Decode, Execute, Memory, Write Back 단계별로 필요한 제어 신호를 직접 설정했다.

## Project 03. Pipeline Hazard Analysis and Forwarding

MIPS 5-stage 파이프라인 CPU에서 발생하는 해저드를 분석하고, NOP 삽입과 Forwarding을 적용한 과제이다.

### 주요 내용

* RAW 데이터 해저드 분석
* Branch로 인한 제어 해저드 분석
* Load-use hazard 확인
* `shell_sort.asm`에서 NOP 삽입 위치 조정
* `M_TEXT_FWD.txt`로 ALU forwarding 제어
* Forwarding 적용 전후 cycle 수 비교

### 결과 요약

| 버전                 | 처리 방식                | Cycle 수 |
| ------------------ | -------------------- | ------: |
| Without Forwarding | NOP 중심 해저드 회피        |    3329 |
| With Forwarding    | 일부 ALU forwarding 적용 |    3326 |

### 핵심 정리

일부 ALU-to-ALU 의존성은 Forwarding으로 stall을 줄일 수 있었다.
반면 Branch 명령어는 ID 단계에서 레지스터 값을 사용하므로 ALU Forwarding만으로 해결할 수 없었다.

## Project 04. Cache Performance Analysis

캐시 구조가 프로그램 실행 성능에 미치는 영향을 실험적으로 분석한 과제이다.

### 주요 내용

* Bubble Sort와 Random Access의 캐시 접근 패턴 비교
* Unified Cache와 Split Cache 비교
* L1/L2 cache size 변화 분석
* Associativity 변화에 따른 miss rate 분석
* Block size 변화에 따른 AMAT 비교
* SimpleScalar 기반 benchmark 실험

### 핵심 정리

캐시 성능은 단순히 크기만으로 결정되지 않는다.
프로그램의 메모리 접근 패턴, 지역성, associativity, block size, cache split 여부가 함께 영향을 준다.

## Homework

`Computer Organization and Design, 5th Edition` 책 일부 연습문제 풀이를 정리한 폴더이다.

### 주요 내용

* MIPS instruction format
* CPU performance equation
* CPI and execution time
* Pipeline hazard
* Forwarding and stall
* Cache hit/miss
* AMAT
* Memory hierarchy
* Cache coherence

## Repository Structure

```text
Computer-Architecture/
├── README.md
│
├── Project00/
│   ├── README.md
│   ├── MUX.circ
│   ├── Latch_mux.circ
│   ├── Dff.circ
│   ├── Syn_UpDownC.circ
│   ├── MU0.circ
│   ├── MU0_ram.txt
│   └── report.pdf
│
├── Project01/
│   ├── README.md
│   ├── PLA_AND.txt
│   ├── PLA_OR.txt
│   ├── M_TEXT_SEG.txt
│   ├── reg_dump.txt
│   ├── mem_dump.txt
│   └── report.pdf
│
├── Project02/
│   ├── README.md
│   ├── ROM_DISP.txt
│   ├── ROM_MICRO.txt
│   ├── M_TEXT_SEG.txt
│   ├── M_DATA_SEG.txt
│   └── report.pdf
│
├── Project03/
│   ├── README.md
│   ├── shell_sort.asm
│   ├── M_TEXT_SEG.txt
│   ├── M_TEXT_FWD.txt
│   ├── M_DATA_SEG.txt
│   └── report.pdf
│
├── Project04/
│   ├── README.md
│   └── report.pdf
│
└── Computer-Organization-and-Design/
    └── Homework/
        ├── README.md
        ├── HW1.pdf
        ├── HW2.pdf
        ├── HW3.pdf
        └── HW4.pdf
```

## Environment Note

일부 프로젝트는 수업에서 제공된 시뮬레이터, 테스트벤치, 실행 스크립트, benchmark 환경을 사용했다.

공개 저장소에는 직접 작성하거나 수정한 구현 파일, 보고서, 결과 분석 자료만 포함한다.
학교 제공 자료, 교재 원문 PDF, 시뮬레이터 바이너리, benchmark binary는 포함하지 않는다.

## Tech Stack

```text
Logisim-E
MIPS
Single-Cycle CPU
Multi-Cycle CPU
FSM
Microcode
Pipeline CPU
Forwarding
Cache Memory
AMAT Analysis
SimpleScalar
GTKWave
Verilog Simulation Environment
```

## Summary

이 저장소는 컴퓨터 구조의 주요 개념을 프로젝트 단위로 정리한 학습 기록이다.

기본 논리 회로 설계에서 시작해 CPU 데이터 경로, 제어 신호, 파이프라인 해저드, 캐시 성능 분석까지 단계적으로 다뤘다.
각 프로젝트는 구현 파일과 보고서를 포함하며, 실험 결과와 분석 내용은 개별 README에서 확인할 수 있다.
