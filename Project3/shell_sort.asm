    .text
    .globl main

main:
      addi $2, $0, 0x2000       # $2 ← 0x2000, 메모리 base 주소 설정
      addi $3, $0, 16           # $3 ← 16, 루프 상한값
       # 이부분 포워딩 후 NOP 제거
      add  $4, $0, $3          # $4 ← 16, 루프용 변수 초기화 ($4 사용 시작)

      nop                      # $4를 바로 srl에서 사용하므로, RAW hazard 해결 위해 삽입
      nop
      nop

L1:
      srl  $4, $4, 1           # $4를 오른쪽으로 shift ($4 ← $4 >> 1)

      nop                      # 다음 명령어에서 $4 사용 → blez 명령어는 ID 단계에서 비교하므로
      nop                      # forwarding 불가능 → 완전한 stall 필요
      nop

      blez $4, done            # $4 ≤ 0 이면 종료 (제어 해저드 발생 가능)

      nop                      # branch delay slot 또는 pipeline 비움용

      add  $5, $4, $0          # $5 ← $4 값 복사 (이후 inner loop 사용용도)

      nop                      # $5 바로 다음 명령 slt에서 사용됨 → RAW 해저드
      nop
      nop

L2:
      slt  $1, $5, $3          # if($5 < $3) $1 ← 1

      nop                      # beq에서 $1 사용 → ID 단계에서 비교 수행됨 → forwarding 불가능
      nop
      nop

      beq  $1, $0, L1          # $5 ≥ $3이면 outer loop 다음 단계로

      nop                      # branch delay slot 또는 pipeline 정렬용

      sll  $6, $5, 2           # $6 ← $5 * 4 (워드 주소 계산용)

      nop                      # 다음 명령어 add에서 $6 사용됨 → RAW 해저드 대응용
      nop
      nop

      add  $6, $6, $2          # $6 ← $6 + base 주소 → 실제 배열 주소

      nop                      # lw에서 주소로 $6 사용 → forwarding 필요 또는 NOP
                               # forwarding 없으면 반드시 stall 필요

      lw   $7, 0($6)           # $7 ← Memory[$6] → 정렬 기준값

      nop                      # 이후 $7을 연산에 바로 사용하므로 RAW 해저드 발생
      nop
      nop

      add  $8, $5, $0          # $8 ← $5 (inner 루프 인덱스 저장)

      nop                      # $8 바로 sub에서 사용됨 → RAW 해저드
      nop 
      nop

L3:
      sub  $9, $8, $4          # $9 ← $8 - $4 → 비교를 위한 인덱스 차이 계산

      nop                      # bltz에서 $9 바로 사용됨 → ID 단계에서 사용 → forwarding 불가
      nop
      nop

      bltz $9, L4              # $9 < 0 이면 L4로 → inner loop 탈출

      nop                      # branch delay slot 또는 pipeline flush 대기용

      sll  $10, $9, 2          # $10 ← $9 * 4 → 배열 offset

      nop                      # 다음 명령어 add에서 $10 사용 → RAW 해저드 대응
      nop
      nop

      add  $10, $2, $10        # $10 ← base + offset → 비교 대상의 주소

      nop                      # lw에서 $10 주소로 사용됨 → forwarding 없으면 stall 필요

      lw   $11, 0($10)         # $11 ← Memory[$10] → 비교 대상 값

      nop                      # $11을 slt에 바로 사용 → RAW 해저드
      nop
      nop

      slt  $1, $7, $11         # $1 ← ($7 < $11) → 비교 결과 저장

      nop                      # $1을 beq에서 바로 사용 → branch는 ID에서 비교 → forwarding 불가
      nop
      nop

      beq  $1, $0, L4          # 만약 $7 ≥ $11이면 L4로 건너뛰기 (정렬 조건 위배)

      nop                      # branch delay slot

      sw   $11, 0($6)          # Memory[$6] ← $11 → 값 덮어쓰기

      nop                      # 다음 add에서 $6 사용됨 → RAW 해저드
      nop
      nop

      add  $6, $10, $0         # $6 ← $10 (주소 교체용)

      add  $8, $9, $0          # $8 ← $9 → 인덱스 업데이트

      nop                      # 다음 반복 전 RAW 해저드 방지
      nop
      nop

      j    L3                  # inner loop 반복

      nop                      # jump delay slot

L4:
      sw   $7, 0($6)           # Memory[$6] ← $7 (마지막 비교 후 저장)

      addi $5, $5, 1           # $5 ← $5 + 1 → inner loop index 증가

      nop                      # 다음 loop로 RAW 해저드 방지

      j    L2                  # inner loop로 점프

      nop                      # jump delay slot

done:
      break                    # 프로그램 종료
