# Project 04. Cache Performance Analysis

캐시(Cache) 구조가 프로그램 실행 성능에 미치는 영향을 실험적으로 분석한 과제이다.

MIPS 파이프라인 시뮬레이션과 SimpleScalar 기반 benchmark 실험을 통해 캐시 구성 방식에 따른 miss rate와 AMAT(Average Memory Access Time)를 비교했다.

## Project Overview

이 프로젝트는 캐시를 직접 구현하는 과제라기보다, 캐시 구조와 메모리 접근 패턴이 성능에 어떤 영향을 주는지 분석하는 실험 과제이다.

주요 분석 대상은 다음과 같다.

```text
1. Bubble Sort와 Random Access의 캐시 접근 패턴 비교
2. Unified Cache와 Split Cache 성능 비교
3. L1/L2 Cache 크기 변화에 따른 성능 분석
4. Associativity 변화에 따른 miss rate 분석
5. Block size 변화에 따른 AMAT 비교
```

## Experiment Structure

| Phase   | 실험 내용                           | 분석 기준                    |
| ------- | ------------------------------- | ------------------------ |
| Phase 1 | Bubble Sort vs Random Access    | Cache hit/miss, locality |
| Phase 2 | SPEC benchmark cache simulation | Miss rate, AMAT          |

## Phase 1. MIPS Cache Simulation

MIPS 5-stage pipeline 환경에서 Bubble Sort와 Random Access 프로그램의 캐시 동작을 비교했다.

실험 환경은 다음과 같다.

```text
Instruction Cache : 64KB, Direct-mapped, 16B block
Data Cache        : 64KB, 2-way set associative, 16B block, LRU
L2 Cache          : enabled
```

## Bubble Sort

Bubble Sort는 인접한 배열 원소를 반복적으로 비교하고 교환하는 구조이다.

이로 인해 메모리 접근이 연속적이며, 같은 캐시 블록을 반복해서 사용할 가능성이 높다.

```text
- 높은 공간 지역성(Spatial Locality)
- 높은 시간 지역성(Temporal Locality)
- 초기 compulsory miss 이후 cache hit 증가
```

실험 결과, Bubble Sort는 초기 miss 이후 대부분의 접근이 hit으로 처리되었다.

## Random Access

Random Access는 메모리 주소를 불규칙하게 접근하는 구조이다.

이전 접근에서 로드한 캐시 블록을 다시 사용할 가능성이 낮기 때문에 miss가 자주 발생한다.

```text
- 낮은 공간 지역성
- 낮은 캐시 재사용률
- 지속적인 cache miss 발생
- CPU wait 증가
```

동일한 캐시 구조에서도 프로그램의 메모리 접근 패턴에 따라 캐시 성능이 크게 달라지는 것을 확인했다.

## AMAT Analysis

AMAT는 평균 메모리 접근 시간을 의미한다.

```text
AMAT = Hit Time + (Miss Rate × Miss Penalty)
```

Phase 1의 실험 결과는 다음과 같이 정리된다.

| Program       | Miss Rate | AMAT |
| ------------- | --------: | ---: |
| Bubble Sort   |        7% |    8 |
| Random Access |       25% |   26 |

Bubble Sort는 높은 지역성으로 인해 낮은 miss rate를 보였다.
Random Access는 불규칙한 접근 패턴 때문에 miss rate와 AMAT가 모두 높게 나타났다.

## Phase 2. SimpleScalar Benchmark Simulation

SimpleScalar 기반 실험에서는 SPEC benchmark 프로그램을 대상으로 다양한 캐시 구성을 비교했다.

사용한 benchmark는 다음과 같다.

```text
go
m88ksim
swim
```

각 benchmark에 대해 다음 실험을 수행했다.

```text
Simulation 1 : Unified Cache vs Split Cache
Simulation 2 : L1/L2 Cache Size
Simulation 3 : Associativity
Simulation 4 : Block Size
```

## Simulation 1. Unified Cache vs Split Cache

Unified Cache는 명령어와 데이터를 하나의 캐시에서 처리한다.
Split Cache는 Instruction Cache와 Data Cache를 분리한다.

| 구조            | 특징                               |
| ------------- | -------------------------------- |
| Unified Cache | 공간 활용이 유연하지만 명령어/데이터 충돌 가능       |
| Split Cache   | 동시 접근에 유리하지만 각 캐시의 사용 가능 공간이 줄어듦 |

실험 결과, benchmark에 따라 두 구조의 성능 차이가 다르게 나타났다.

`go`, `m88ksim`, `swim` 모두 set 수가 증가할수록 miss rate와 AMAT가 감소하는 경향을 보였다.

## Simulation 2. L1/L2 Cache Size

L1과 L2 캐시 크기 조합을 바꾸며 성능을 비교했다.

일반적으로 캐시 크기가 커지면 miss rate는 감소하지만, 모든 경우에 AMAT가 단순히 좋아지는 것은 아니다.

특히 L2 크기가 줄어드는 구성에서는 L1 miss 이후의 penalty가 커질 수 있기 때문에 전체 성능이 악화될 수 있다.

## Simulation 3. Associativity

Associativity를 1-way, 2-way, 4-way, 8-way로 변경하며 실험했다.

Associativity가 증가하면 같은 set 안에 더 많은 block을 저장할 수 있어 conflict miss가 줄어든다.

```text
1-way  → conflict miss 발생 가능성 높음
2-way  → 충돌 감소
4-way  → miss rate 추가 감소
8-way  → 높은 associativity, 낮은 miss rate
```

다만 associativity가 커질수록 하드웨어 복잡도와 접근 시간이 증가할 수 있으므로, 무조건 높은 associativity가 최적이라고 볼 수는 없다.

## Simulation 4. Block Size

Block size를 변경하며 miss rate와 AMAT를 비교했다.

Block size가 커지면 한 번의 miss로 더 많은 데이터를 가져올 수 있기 때문에 공간 지역성이 높은 프로그램에서는 성능이 좋아질 수 있다.

반면 지역성이 낮은 프로그램에서는 불필요한 데이터까지 캐시에 적재되어 cache pollution이 발생할 수 있다.

## Key Findings

| 분석 항목            | 결론                                    |
| ---------------- | ------------------------------------- |
| Locality         | 캐시 성능은 프로그램의 지역성에 크게 의존               |
| Unified vs Split | 구조별 장단점이 있으며 benchmark 특성에 따라 결과가 달라짐 |
| Cache Size       | 크기 증가가 성능 개선으로 이어질 수 있으나 포화 구간 존재     |
| Associativity    | conflict miss 감소에 효과적이지만 복잡도 증가       |
| Block Size       | 공간 지역성이 높은 경우 효과적, 낮은 경우 오히려 비효율 가능   |

## File Structure

```text
Project04/
├── README.md
└── report.pdf
```

## Environment Note

실험은 수업에서 제공된 MIPS cache simulation 환경과 SimpleScalar benchmark 환경을 사용해 수행했다.

제공된 시뮬레이터, benchmark binary, input data, trace file은 저장소에 포함하지 않는다.
저장소에는 직접 작성한 분석 보고서와 실험 결과 요약만 포함한다.

## Report

자세한 실험 조건, 파형 분석, benchmark별 표, AMAT 계산 과정은 `report.pdf`에 정리했다.

## Tech Stack

* Computer Architecture
* Cache Memory
* MIPS Pipeline Simulation
* SimpleScalar
* SPEC Benchmark
* AMAT Analysis
* Cache Hit/Miss Analysis
* Locality Analysis
* Unified Cache
* Split Cache
* Associativity
* Block Size

## Summary

이 과제는 캐시 성능이 단순히 캐시 크기 하나로 결정되지 않는다는 점을 실험적으로 확인한 과제이다.

Bubble Sort처럼 지역성이 높은 프로그램은 비교적 단순한 캐시 구조에서도 높은 hit rate를 보였다.
반면 Random Access처럼 불규칙한 메모리 접근을 수행하는 프로그램은 miss가 자주 발생해 AMAT가 크게 증가했다.

또한 SimpleScalar benchmark 실험을 통해 cache size, associativity, block size, unified/split 구조가 프로그램별로 서로 다른 영향을 준다는 점을 확인했다.

결론적으로 캐시 설계는 하나의 고정된 정답이 아니라, workload의 메모리 접근 패턴과 성능 목표에 따라 달라져야 한다.
