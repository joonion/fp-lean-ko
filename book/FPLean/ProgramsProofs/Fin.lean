module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.Fin"

#doc (Manual) "상한이 있는 수" =>
%%%
tag := "Fin"
file := "Bounded-Numbers"
%%%

{anchorName sundries}`Array`를 {anchorName sundries}`Nat` 인덱스로 조회하는 {anchorTerm sundries}`GetElem` 인스턴스에는 주어진 {anchorName sundries}`Nat` 값이 배열의 크기보다 작다는 증명이 필요하다. 실제 코드에서는 인덱스와 그 증명을 함수에 함께 전달할 일이 많다. 이 둘을 따로 전달하는 대신 {anchorName Fin}`Fin`이라는 타입으로 인덱스와 증명을 한 값에 묶을 수 있다. 그러면 코드를 읽기도 쉬워진다.

{anchorTerm sundries}`Fin n`은 {anchorName sundries}`n`보다 작은 자연수를 나타낸다. 예를 들어 {anchorTerm sundries}`Fin 3`의 값은 {anchorTerm sundries}`0`, {anchorTerm sundries}`1`, {anchorTerm sundries}`2`이고, {anchorTerm sundries}`Fin 0`에는 값이 하나도 없다. {anchorName Fin}`Fin`의 정의는 {anchorName sundries}`Subtype`의 정의와 비슷하다. {anchorTerm sundries}`Fin n`은 {anchorName Fin}`Nat` 값 하나와 그 값이 {anchorName sundries}`n`보다 작다는 증명을 담은 구조체다.

```anchor Fin
structure Fin (n : Nat) where
  val  : Nat
  isLt : LT.lt val n
```

Lean에는 {anchorName Fin}`Fin` 값을 수처럼 편리하게 쓸 수 있도록 {anchorName sundries}`ToString`과 {anchorName sundries}`OfNat` 인스턴스가 마련되어 있다. 예를 들어 {anchorTerm fiveFinEight}`#eval (5 : Fin 8)`를 실행하면 {lit}`{val := 5, isLt := _}` 같은 구조체 표현 대신 {anchorInfo fiveFinEight}`5`가 출력된다.

{anchorName Fin}`Fin`의 {anchorName sundries}`OfNat` 인스턴스는 주어진 수가 상한을 넘어도 실패하지 않는다. 그 수를 상한으로 나눈 나머지를 반환한다. 따라서 {anchorTerm finOverflow}`#eval (45 : Fin 10)`를 실행하면 컴파일 오류가 발생하지 않고 {anchorInfo finOverflow}`5`가 나온다.

찾은 인덱스를 반환할 때 타입을 {anchorName Fin}`Fin`으로 정하면 인덱스와 원래 자료구조의 관계가 더 잘 드러난다. {ref "proving-termination"}[앞 절]에서 작성한 {anchorName ArrayFind}`Array.find`는 인덱스를 반환하지만, 호출한 쪽에서는 그 인덱스로 곧바로 배열을 조회할 수 없다. 인덱스가 유효하다는 정보가 사라졌기 때문이다. 반환 타입을 더 구체적으로 정하면 프로그램이 크게 복잡해지지 않으면서 반환값을 바로 쓸 수 있다.

```anchor ArrayFindHelper
def findHelper (arr : Array α) (p : α → Bool) (i : Nat) :
    Option (Fin arr.size × α) :=
  if h : i < arr.size then
    let x := arr[i]
    if p x then
      some (⟨i, h⟩, x)
    else findHelper arr p (i + 1)
  else none
```

```anchor ArrayFind
def Array.find (arr : Array α) (p : α → Bool) : Option (Fin arr.size × α) :=
  findHelper arr p 0
```

# 연습문제
%%%
tag := "Fin-exercises"
%%%

인수보다 1 큰 값이 범위 안에 있으면 그 값을 {anchorName nextThreeFin}`Fin`으로 반환하고, 범위를 벗어나면 {anchorName ArrayFindHelper}`none`을 반환하는 함수 {anchorTerm exercise}`Fin.next? : Fin n → Option (Fin n)`를 작성하라. 먼저 다음 식을 평가하라.
```anchor nextThreeFin
#eval (3 : Fin 8).next?
```
출력이 다음과 같은지 확인하라.
```anchorInfo nextThreeFin
some 4
```
이어서 다음 식을 평가하라.
```anchor nextSevenFin
#eval (7 : Fin 8).next?
```
이때는 다음과 같이 출력되는지 확인하라.
```anchorInfo nextSevenFin
none
```
