module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.InsertionSort"

#doc (Manual) "삽입 정렬과 배열의 제자리 갱신" =>
%%%
tag := "insertion-sort-mutation"
file := "Insertion-Sort-and-Array-Mutation"
%%%

삽입 정렬은 최악의 경우에 걸리는 시간으로 보면 최적의 정렬 알고리즘은 아니지만, 다음과 같은 장점이 있다.
 * 단순해서 구현하고 이해하기 쉽다.
 * 별도의 실행 공간이 필요 없는 제자리 알고리즘이다.
 * 안정 정렬이다.
 * 입력이 이미 거의 정렬되어 있으면 빠르다.

Lean의 메모리 관리 방식 덕분에 제자리 알고리즘은 특히 유용하다. 원래대로라면 배열을 복사해야 하는 연산도 상황에 따라 기존 배열을 직접 수정하도록 최적화할 수 있다. 배열 안에서 두 원소의 위치를 맞바꾸는 연산이 한 예다.

자바스크립트, JVM, .NET을 비롯해 메모리를 자동으로 관리하는 언어와 런타임 시스템은 대개 추적 방식의 가비지 컬렉션을 사용한다. 메모리를 회수할 때 시스템은 호출 스택과 전역 값 같은 여러 _루트_(root)에서 출발해 포인터를 재귀적으로 따라가며 도달할 수 있는 값을 찾는다. 어느 루트에서도 도달할 수 없는 값은 할당을 해제해 메모리를 회수한다.

파이썬, 스위프트, Lean 등에서 사용하는 참조 카운팅(reference counting)은 추적 방식과 다른 방법이다. 참조 카운팅 시스템에서는 메모리의 객체마다 자신을 가리키는 참조의 수를 기록하는 필드가 있다. 새 참조가 생기면 참조 수를 하나 늘리고, 참조가 사라지면 하나 줄인다. 참조 수가 0이 되면 그 즉시 객체의 할당을 해제한다.

참조 카운팅에는 추적 방식에 비해 큰 단점이 하나 있다. 순환 참조가 있으면 메모리가 누수될 수 있다. 객체 $`A`가 객체 $`B`를 참조하고 객체 $`B`가 객체 $`A`를 참조하면, 프로그램의 다른 곳에서는 $`A`도 $`B`도 참조하지 않더라도 두 객체의 할당은 해제되지 않는다. 순환 참조는 제약 없는 재귀나 가변 참조에서 생긴다. Lean은 둘 다 지원하지 않으므로 순환 참조를 구성할 수 없다.

참조 카운팅을 사용하면 Lean 런타임에서 자료구조의 할당과 해제를 담당하는 기본 연산이 참조 수가 곧 0이 될지를 확인할 수 있다. 그럴 때는 새 객체를 할당하는 대신 기존 객체를 재사용할 수 있다. 큰 배열을 다룰 때 특히 중요한 성질이다.


Lean 배열의 삽입 정렬을 구현할 때는 다음 두 기준을 만족해야 한다.
 1. {kw}`partial` 표시 없이도 Lean이 함수 정의를 받아들여야 한다.
 2. 다른 곳에서 참조하지 않는 배열을 받으면 새 배열을 할당하지 않고 그 배열을 제자리에서 수정해야 한다.

첫 번째 기준은 확인하기 쉽다. Lean이 정의를 받아들이면 된다. 두 번째 기준은 별도로 시험할 방법이 필요하다. Lean은 다음 시그니처를 갖는 내장 함수 {anchorName dbgTraceIfSharedSig}`dbgTraceIfShared`를 제공한다.
```anchor dbgTraceIfSharedSig
#check dbgTraceIfShared
```
```anchorInfo dbgTraceIfSharedSig
dbgTraceIfShared.{u} {α : Type u} (s : String) (a : α) : α
```
이 함수는 문자열과 값을 인수로 받는다. 그 값을 가리키는 참조가 둘 이상이면 전달받은 문자열이 들어간 메시지를 표준 오류에 출력하고, 반환값으로는 인수로 받은 값을 그대로 돌려준다. 엄밀히 말하면 순수 함수는 아니다. 개발 중에 메모리를 새로 할당하고 복사하는 대신 실제로 재사용하는지 확인하는 용도로만 마련된 함수다.

{anchorName dbgTraceIfSharedSig}`dbgTraceIfShared`를 처음 쓸 때 한 가지 주의할 점이 있다. {kw}`#eval`로 평가하면 컴파일한 코드를 실행할 때보다 훨씬 많은 값이 공유된다고 보고되어 혼동하기 쉽다. 이 실험은 편집기에서 평가하는 대신 {lit}`lake`로 실행 파일을 빌드해서 해야 한다.

삽입 정렬에는 반복문이 두 개 있다. 바깥쪽 반복문은 정렬할 배열의 왼쪽에서 오른쪽으로 포인터를 옮긴다. 한 번 반복할 때마다 포인터 왼쪽 구간은 정렬되어 있고 오른쪽은 아직 정렬되지 않았을 수 있다. 안쪽 반복문은 포인터가 가리키는 원소를 왼쪽으로 옮기다가 알맞은 자리를 찾아 루프 불변식이 다시 성립하면 멈춘다. 즉 한 번 반복할 때마다 배열의 다음 원소를 정렬된 구간의 알맞은 자리에 삽입한다.

# 안쪽 반복문
%%%
tag := "inner-insertion-sort-loop"
%%%

삽입 정렬의 안쪽 반복문은 배열과 삽입할 원소의 인덱스를 받는 꼬리 재귀 함수로 구현할 수 있다. 삽입할 원소를 바로 왼쪽 원소와 계속 맞바꾸다가 왼쪽 원소가 더 작거나 배열의 맨 앞에 이르면 멈춘다. 안쪽 반복문은 배열의 인덱스로 쓰는 {anchorName insertSorted}`Fin` 안의 {anchorName insertionSortLoop}`Nat`에 대한 구조적 재귀 함수다.

```anchor insertSorted
def insertSorted [Ord α] (arr : Array α) (i : Fin arr.size) : Array α :=
  match i with
  | ⟨0, _⟩ => arr
  | ⟨i' + 1, _⟩ =>
    match Ord.compare arr[i'] arr[i] with
    | .lt | .eq => arr
    | .gt =>
      insertSorted (arr.swap i' i) ⟨i', by grind⟩
```
인덱스 {anchorName insertSorted}`i`가 {anchorTerm insertSorted}`0`이면 삽입할 원소가 정렬된 구간의 맨 앞까지 왔으므로 가장 작은 원소다. 인덱스가 {anchorTerm insertSorted}`i' + 1`이면 인덱스 {anchorName insertSorted}`i'`의 원소와 {anchorName insertSorted}`i`의 원소를 비교한다. 여기서 {anchorName insertSorted}`i`의 타입은 {anchorTerm insertSorted}`Fin arr.size`이지만 {anchorName insertSorted}`i'`는 {anchorName insertSorted}`i`의 {anchorName names}`val` 필드에서 얻은 값이므로 보통의 {anchorName insertionSortLoop}`Nat`이다. 그래도 배열 인덱스 표기를 검사하는 자동 증명 기능에는 선형 정수 산술 풀이기가 있어서 {anchorName insertSorted}`i'`를 곧바로 인덱스로 쓸 수 있다.

이제 두 원소를 조회해 비교한다. 왼쪽 원소가 삽입할 원소보다 작거나 같으면 루프 불변식이 다시 성립하므로 반복을 마친다. 왼쪽 원소가 더 크면 둘을 맞바꾸고 안쪽 반복을 다시 시작한다. {anchorName names}`Array.swap`은 두 인덱스를 모두 {anchorName names}`Nat`으로 받는다. 내부에서는 배열 인덱싱과 같은 택틱으로 두 인덱스가 범위 안에 있는지 확인한다.

하지만 재귀 호출에서 쓸 {anchorName names}`Fin` 값을 만들려면 두 원소를 맞바꾼 배열에서도 {anchorName insertSorted}`i'`가 범위 안에 있다는 증명이 필요하다. {anchorTerm insertSorted}`grind` 택틱의 데이터베이스에는 두 원소를 맞바꾸어도 배열의 크기는 그대로라는 사실이 들어 있다. {anchorTerm insertSorted}`grind`는 이 사실과 원래 배열에서 {anchorTerm insertSorted}`i' + 1`이 범위 안에 있다는 사실로부터 교환 후에도 {anchorName insertSorted}`i'`가 범위 안에 있다고 결론짓는다.


# 바깥쪽 반복문
%%%
tag := "outer-insertion-sort-loop"
%%%

삽입 정렬의 바깥쪽 반복문은 왼쪽에서 오른쪽으로 포인터를 옮기며, 매번 {anchorName insertionSortLoop}`insertSorted`를 호출해 포인터가 가리키는 원소를 배열의 알맞은 자리에 삽입한다. 반복문의 기본 형태는 {anchorTerm etc}`Array.map`의 구현과 비슷하다.
```anchor insertionSortLoopTermination
def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
```
모든 재귀 호출에서 감소하는 인수가 없으므로 오류가 발생한다.
```anchorError insertionSortLoopTermination
fail to show termination for
  insertionSortLoop
with errors
failed to infer structural recursion:
Not considering parameter α of insertionSortLoop:
  it is unchanged in the recursive calls
Not considering parameter #2 of insertionSortLoop:
  it is unchanged in the recursive calls
Cannot use parameter arr:
  the type Array α does not have a `.brecOn` recursor
Cannot use parameter i:
  failed to eliminate recursive application
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
            arr i #1
1) 569:4-55   ? ?  ?

#1: arr.size - i

Please use `termination_by` to specify a decreasing measure.
```
반복할 때마다 {anchorName insertionSortLoop}`Nat` 값이 고정된 상한을 향해 커지면 Lean은 함수가 종료함을 증명할 수 있다. 하지만 이 함수에서는 매번 {anchorName insertionSortLoop}`insertSorted`를 호출한 결과로 배열을 교체하므로 상한이 고정되어 있지 않다.

종료성 증명을 작성하기에 앞서 {kw}`partial` 한정자를 붙여 정의를 시험해 보자. 그러면 원하는 결과가 나오는지 먼저 확인할 수 있다.

```anchor partialInsertionSortLoop
partial def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
```
```anchor insertionSortPartialOne
#eval insertionSortLoop #[5, 17, 3, 8] 0
```
```anchorInfo insertionSortPartialOne
#[3, 5, 8, 17]
```
```anchor insertionSortPartialTwo
#eval insertionSortLoop #["metamorphic", "igneous", "sedimentary"] 0
```
```anchorInfo insertionSortPartialTwo
#["igneous", "metamorphic", "sedimentary"]
```

## 종료성
%%%
tag := "insertionSortLoop-termination"
%%%

이번에도 처리 중인 배열의 크기와 인덱스의 차이가 재귀 호출마다 감소하므로 함수가 종료한다. 하지만 이번에는 Lean이 {kw}`termination_by` 절을 받아들이지 않는다.
```anchor insertionSortLoopProof1
def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
termination_by arr.size - i
```
```anchorError insertionSortLoopProof1
failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Nat
h : i < arr.size
⊢ (insertSorted arr ⟨i, h⟩).size - (i + 1) < arr.size - i
```
문제는 {anchorName insertionSortLoop}`insertSorted`가 입력과 같은 크기의 배열을 반환한다는 것을 Lean이 알 수 없다는 데 있다. {anchorName insertionSortLoop}`insertionSortLoop`가 종료함을 증명하려면 먼저 {anchorName insertionSortLoop}`insertSorted`가 배열의 크기를 바꾸지 않는다는 사실을 증명해야 한다. 우선 오류 메시지에서 증명하지 못한 종료 조건을 함수에 복사하고 {anchorTerm insertionSortLoopSorry}`sorry`로 ‘증명’해 두면 Lean이 임시로 함수를 받아들인다.
```anchor insertionSortLoopSorry
def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    have : (insertSorted arr ⟨i, h⟩).size - (i + 1) < arr.size - i := by
      sorry
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
termination_by arr.size - i
```
```anchorWarning insertionSortLoopSorry
declaration uses `sorry`
```

{anchorName insertionSortLoop}`insertSorted`는 삽입할 원소의 인덱스에 대한 구조적 재귀 함수이므로 인덱스에 대한 귀납법으로 증명해 보자. 기초 단계에서는 배열을 그대로 반환하므로 길이도 그대로다. 귀납 단계의 귀납 가정은 인덱스를 하나 줄여 재귀 호출하면 배열의 길이가 변하지 않는다는 것이다. 두 가지 경우가 있다. 원소가 정렬된 구간의 알맞은 자리에 도달했다면 배열을 그대로 반환하므로 길이가 변하지 않는다. 그렇지 않으면 이웃 원소와 위치를 맞바꾸고 재귀 호출한다. 두 원소의 위치를 맞바꾸어도 배열의 크기는 같다. 또 귀납 가정에 따르면 다음 인덱스로 재귀 호출한 결과의 크기는 그 호출에 넘긴 배열의 크기와 같다. 따라서 전체 과정에서도 크기가 변하지 않는다.

말로 서술한 이 정리를 Lean으로 옮기고 이 장에서 익힌 기법을 적용하면 기초 단계를 증명하고 귀납 단계의 일부까지 진행할 수 있다.
```anchor insert_sorted_size_eq_0
theorem insert_sorted_size_eq [Ord α] (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  match i with
  | ⟨j, isLt⟩ =>
    induction j with
    | zero => simp [insertSorted]
    | succ j' ih =>
      simp [insertSorted]
```
귀납 단계에서 {anchorName insert_sorted_size_eq_0}`insertSorted`의 정의로 단순화하니 {anchorName insert_sorted_size_eq_0}`insertSorted` 안에 있던 패턴 매칭이 드러났다.
```anchorError insert_sorted_size_eq_0
unsolved goals
case succ
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Fin arr.size
j' : Nat
ih : ∀ (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
isLt : j' + 1 < arr.size
⊢ (match compare arr[j'] arr[j' + 1] with
    | Ordering.lt => arr
    | Ordering.eq => arr
    | Ordering.gt => insertSorted (arr.swap j' (j' + 1) ⋯ ⋯) ⟨j', ⋯⟩).size =
  arr.size
```
목표에 {kw}`if`나 {kw}`match`가 들어 있을 때 {anchorTerm insert_sorted_size_eq_1}`split` 택틱을 쓰면 실행 경로마다 목표가 하나씩 생긴다. 병합 정렬을 정의할 때 쓴 함수 {anchorName splitList (module := Examples.ProgramsProofs.Inequalities)}`splitList`와 혼동하지 말자.
```anchor insert_sorted_size_eq_1
theorem insert_sorted_size_eq [Ord α] (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  match i with
  | ⟨j, isLt⟩ =>
    induction j with
    | zero => simp [insertSorted]
    | succ j' ih =>
      simp [insertSorted]
      split
```
대개 중요한 것은 명제를 _어떻게_ 증명했는지가 아니라 _증명했다_는 사실이므로 Lean은 출력에서 증명을 보통 {lit}`⋯`로 줄여 표시한다. 새 목표마다 어느 분기에서 생겼는지 나타내는 가정도 하나 있다. 여기서는 그 이름이 {lit}`heq✝`다.
```anchorError insert_sorted_size_eq_1
unsolved goals
case h_1
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Fin arr.size
j' : Nat
ih : ∀ (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
isLt : j' + 1 < arr.size
x✝ : Ordering
heq✝ : compare arr[j'] arr[j' + 1] = Ordering.lt
⊢ arr.size = arr.size

case h_2
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Fin arr.size
j' : Nat
ih : ∀ (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
isLt : j' + 1 < arr.size
x✝ : Ordering
heq✝ : compare arr[j'] arr[j' + 1] = Ordering.eq
⊢ arr.size = arr.size

case h_3
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Fin arr.size
j' : Nat
ih : ∀ (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
isLt : j' + 1 < arr.size
x✝ : Ordering
heq✝ : compare arr[j'] arr[j' + 1] = Ordering.gt
⊢ (insertSorted (arr.swap j' (j' + 1) ⋯ ⋯) ⟨j', ⋯⟩).size = arr.size
```
간단한 두 경우의 증명을 따로 쓰는 대신 {anchorTerm insert_sorted_size_eq_2}`split` 뒤에 {anchorTerm insert_sorted_size_eq_2}`<;> try rfl`을 붙이면 그 두 경우는 바로 해결되고 목표가 하나만 남는다.
```anchor insert_sorted_size_eq_2
theorem insert_sorted_size_eq [Ord α] (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  match i with
  | ⟨j, isLt⟩ =>
    induction j with
    | zero => simp [insertSorted]
    | succ j' ih =>
      simp [insertSorted]
      split <;> try rfl
```
```anchorError insert_sorted_size_eq_2
unsolved goals
case h_3
α : Type u_1
inst✝ : Ord α
arr : Array α
i : Fin arr.size
j' : Nat
ih : ∀ (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
isLt : j' + 1 < arr.size
x✝ : Ordering
heq✝ : compare arr[j'] arr[j' + 1] = Ordering.gt
⊢ (insertSorted (arr.swap j' (j' + 1) ⋯ ⋯) ⟨j', ⋯⟩).size = arr.size
```

아쉽게도 이 목표를 증명하기에는 귀납 가정이 충분히 강하지 않다. 귀납 가정은 {anchorName insert_sorted_size_eq_3}`arr`에 {anchorName insert_sorted_size_eq_3}`insertSorted`를 호출하면 크기가 변하지 않는다고 말한다. 하지만 목표는 두 원소를 맞바꾼 배열로 재귀 호출해도 크기가 변하지 않음을 보이는 것이다. 증명을 완성하려면 작은 인덱스와 함께 {anchorName insert_sorted_size_eq_3}`insertSorted`에 전달하는 배열이 _무엇이든_ 적용할 수 있는 귀납 가정이 필요하다.

{anchorTerm insert_sorted_size_eq_3}`induction` 택틱의 {anchorTerm insert_sorted_size_eq_3}`generalizing` 옵션을 사용하면 귀납 가정을 강화할 수 있다. 이 옵션은 기초 단계와 귀납 가정, 귀납 단계의 목표를 생성하는 데 사용할 명제 안에 문맥의 다른 가정도 포함한다. {anchorName insert_sorted_size_eq_3}`arr`에 대해 일반화하면 더 강한 귀납 가정을 얻는다.
```anchor insert_sorted_size_eq_3
theorem insert_sorted_size_eq [Ord α] (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  match i with
  | ⟨j, isLt⟩ =>
    induction j generalizing arr with
    | zero => simp [insertSorted]
    | succ j' ih =>
      simp [insertSorted]
      split <;> try rfl
```
이제 귀납 가정에서 {anchorName insert_sorted_size_eq_3}`arr`는 ‘모든 배열에 대해’에서 양화하는 변수다.
```anchorError insert_sorted_size_eq_3
unsolved goals
case h_3
α : Type u_1
inst✝ : Ord α
j' : Nat
ih : ∀ (arr : Array α) (i : Fin arr.size) (isLt : j' < arr.size), (insertSorted arr ⟨j', isLt⟩).size = arr.size
arr : Array α
i : Fin arr.size
isLt : j' + 1 < arr.size
x✝ : Ordering
heq✝ : compare arr[j'] arr[j' + 1] = Ordering.gt
⊢ (insertSorted (arr.swap j' (j' + 1) ⋯ ⋯) ⟨j', ⋯⟩).size = arr.size
```

:::paragraph
하지만 이런 식으로는 증명이 갈수록 복잡해진다. 다음 단계에서는 두 원소를 맞바꾼 배열의 길이를 나타내는 변수를 도입하고 그 값이 {anchorTerm insert_sorted_size_eq_3}`arr.size`와 같음을 보여야 한다. 또 그 변수가 재귀 호출로 얻은 배열의 길이와도 같음을 보인 뒤 두 등식을 연결해야 한다. 이럴 때는 함수적 귀납법을 쓰면 훨씬 쉽다.
```anchor insert_sorted_size_eq_funInd1
theorem insert_sorted_size_eq [Ord α]
    (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  fun_induction insertSorted with
  | case1 arr => skip
  | case2 arr i this isLt => skip
  | case3 arr i this isEq => skip
  | case4 arr i this isGt ih => skip
```
첫 번째 목표는 인덱스가 {anchorTerm insertSorted}`0`인 경우다. 배열을 전혀 수정하지 않으므로 크기가 같다는 증명도 간단하다.
```anchorError insert_sorted_size_eq_funInd1
unsolved goals
case case1
α : Type u_1
inst✝ : Ord α
arr✝ arr : Array α
isLt✝ : 0 < arr.size
⊢ arr.size = arr.size
```
다음 두 목표는 서로 같다. 원소를 비교한 결과가 {anchorName insertSorted}`.lt`인 경우와 {anchorName insertSorted}`.eq`인 경우에 해당한다. 지역 가정 {anchorName insert_sorted_size_eq_funInd1}`isLt`와 {anchorName insert_sorted_size_eq_funInd1}`isEq`을 이용하면 {anchorTerm insertSorted}`match`의 올바른 분기를 선택할 수 있다.
```anchorError insert_sorted_size_eq_funInd1
unsolved goals
case case2
α : Type u_1
inst✝ : Ord α
arr✝ arr : Array α
i : Nat
this : i + 1 < arr.size
isLt : compare arr[i] arr[⟨i.succ, this⟩] = Ordering.lt
⊢ (match compare arr[i] arr[⟨i.succ, this⟩] with
    | Ordering.lt => arr
    | Ordering.eq => arr
    | Ordering.gt => insertSorted (arr.swap i ↑⟨i.succ, this⟩ ⋯ ⋯) ⟨i, ⋯⟩).size =
  arr.size
```
```anchorError insert_sorted_size_eq_funInd1
unsolved goals
case case3
α : Type u_1
inst✝ : Ord α
arr✝ arr : Array α
i : Nat
this : i + 1 < arr.size
isEq : compare arr[i] arr[⟨i.succ, this⟩] = Ordering.eq
⊢ (match compare arr[i] arr[⟨i.succ, this⟩] with
    | Ordering.lt => arr
    | Ordering.eq => arr
    | Ordering.gt => insertSorted (arr.swap i ↑⟨i.succ, this⟩ ⋯ ⋯) ⟨i, ⋯⟩).size =
  arr.size
```
마지막 경우에는 {anchorTerm insertSorted}`match`를 축약한 뒤에도 다음 삽입 단계가 배열의 크기를 보존한다는 것을 증명할 일이 남는다. 귀납 가정에 따르면 다음 단계의 결과는 원소를 교환한 배열과 크기가 같다. 목표는 그 결과가 원래 배열과도 크기가 같음을 보이는 것이다.
```anchorError insert_sorted_size_eq_funInd1
unsolved goals
case case4
α : Type u_1
inst✝ : Ord α
arr✝ arr : Array α
i : Nat
this : i + 1 < arr.size
isGt : compare arr[i] arr[⟨i.succ, this⟩] = Ordering.gt
ih : (insertSorted (arr.swap i ↑⟨i.succ, this⟩ ⋯ ⋯) ⟨i, ⋯⟩).size = (arr.swap i ↑⟨i.succ, this⟩ ⋯ ⋯).size
⊢ (match compare arr[i] arr[⟨i.succ, this⟩] with
    | Ordering.lt => arr
    | Ordering.eq => arr
    | Ordering.gt => insertSorted (arr.swap i ↑⟨i.succ, this⟩ ⋯ ⋯) ⟨i, ⋯⟩).size =
  arr.size
```
:::

:::paragraph
{tactic}`grind` 택틱으로 네 경우를 모두 처리할 수 있다.
```anchor insert_sorted_size_eq_funInd
theorem insert_sorted_size_eq [Ord α]
    (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  fun_induction insertSorted <;> grind
```
:::

:::paragraph
이제 이 증명을 사용해 {anchorName insertionSortLoopSorry}`insertionSortLoop`에 남겨 둔 {anchorTerm insertionSortLoopSorry}`sorry`를 없앨 수 있다. 이 정리를 알려 주면 {anchorTerm insertionSortLoop}`grind`가 성공한다.
```anchor insertionSortLoop
def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    have : (insertSorted arr ⟨i, h⟩).size - (i + 1) < arr.size - i := by
      grind [insert_sorted_size_eq]
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
termination_by arr.size - i
```
:::


# 정렬을 시작하는 함수
%%%
tag := "insertion-sort-driver-function"
%%%

삽입 정렬 함수는 정렬된 구간과 아직 정렬되지 않은 구간의 경계를 나타내는 인덱스를 {anchorTerm insertionSort}`0`으로 초기화해 {anchorName insertionSort}`insertionSortLoop`를 호출한다.

```anchor insertionSort
def insertionSort [Ord α] (arr : Array α) : Array α :=
   insertionSortLoop arr 0
```

몇 가지 예제로 간단히 시험해 보면 적어도 눈에 띄는 오류는 없다.
```anchor insertionSortNums
#eval insertionSort #[3, 1, 7, 4]
```
```anchorInfo insertionSortNums
#[1, 3, 4, 7]
```
```anchor insertionSortStrings
#eval insertionSort #[ "quartz", "marble", "granite", "hematite"]
```
```anchorInfo insertionSortStrings
#["granite", "hematite", "marble", "quartz"]
```

# 정말 삽입 정렬일까?
%%%
tag := "insertion-sort-in-place"
%%%


삽입 정렬은 _정의상_ 제자리 정렬 알고리즘이다. 최악의 경우 실행 시간이 입력 크기의 제곱에 비례해도 여전히 유용한 까닭은 안정 정렬이면서 별도의 공간을 할당하지 않고, 거의 정렬된 데이터는 효율적으로 처리하기 때문이다. 안쪽 반복문을 한 번 돌 때마다 새 배열을 할당한다면 _진정한_ 삽입 정렬이라고 하기 어렵다.

{anchorName names}`Array.set`이나 {anchorName names}`Array.swap` 같은 Lean의 배열 연산은 대상 배열의 참조 수가 1보다 큰지 검사한다. 그렇다면 코드의 여러 곳에서 같은 배열을 볼 수 있으므로 배열을 복사해야 한다. 복사하지 않으면 Lean은 더 이상 순수 함수형 언어가 아닐 것이다. 반면 참조 수가 정확히 1이라면 다른 곳에서 그 값을 관찰할 수 없다. 이때 배열 기본 연산은 배열을 제자리에서 수정한다. 프로그램의 다른 부분에서 그 변화를 볼 길이 없으므로 영향을 받을 일도 없다.

Lean의 증명 논리가 다루는 대상은 순수 함수형 프로그램이다. 그 아래의 구현 방식까지 다루지는 않는다. 따라서 프로그램이 데이터를 불필요하게 복사하는지 알아보려면 직접 시험하는 것이 가장 좋다. 제자리 갱신을 기대하는 지점마다 {anchorName dbgTraceIfSharedSig}`dbgTraceIfShared` 호출을 추가하자. 해당 값의 참조가 둘 이상이면 지정한 메시지가 {lit}`stderr`에 출력된다.

삽입 정렬에서 제자리 갱신 대신 복사가 일어날 수 있는 지점은 {anchorName names}`Array.swap` 호출 한 곳뿐이다. {anchorTerm insertSorted}`arr.swap i' i`을 {anchorTerm InstrumentedInsertionSort (module := Examples.ProgramsProofs.InstrumentedInsertionSort)}`(dbgTraceIfShared "array to swap" arr).swap i' i`로 바꾸면 배열을 제자리에서 수정할 수 없을 때마다 {lit}`shared RC array to swap`가 출력된다. 다만 함수 호출이 하나 늘었으므로 증명도 그에 맞게 바꾸어야 한다. {anchorName dbgTraceIfSharedSig}`dbgTraceIfShared`가 인수의 길이를 보존한다는 지역 가정을 추가하고 몇 군데의 {anchorTerm InstrumentedInsertionSort (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`grind` 호출에 이를 전달하면 프로그램과 증명을 고칠 수 있다.

배열 공유를 검사하는 코드를 추가한 삽입 정렬의 전체 구현은 다음과 같다.
```anchor InstrumentedInsertionSort (module := Examples.ProgramsProofs.InstrumentedInsertionSort)
def insertSorted [Ord α] (arr : Array α) (i : Fin arr.size) : Array α :=
  match i with
  | ⟨0, _⟩ => arr
  | ⟨i' + 1, _⟩ =>
    have : i' < arr.size := by
      grind
    match Ord.compare arr[i'] arr[i] with
    | .lt | .eq => arr
    | .gt =>
      have : (dbgTraceIfShared "array to swap" arr).size = arr.size := by
        grind [dbgTraceIfShared]
      insertSorted
        ((dbgTraceIfShared "array to swap" arr).swap i' i)
        ⟨i', by grind [dbgTraceIfShared]⟩

theorem insert_sorted_size_eq [Ord α]
    (arr : Array α) (i : Fin arr.size) :
    (insertSorted arr i).size = arr.size := by
  fun_induction insertSorted <;> grind [dbgTraceIfShared]

def insertionSortLoop [Ord α] (arr : Array α) (i : Nat) : Array α :=
  if h : i < arr.size then
    have : (insertSorted arr ⟨i, h⟩).size - (i + 1) < arr.size - i := by
      grind [insert_sorted_size_eq]
    insertionSortLoop (insertSorted arr ⟨i, h⟩) (i + 1)
  else
    arr
termination_by arr.size - i

def insertionSort [Ord α] (arr : Array α) : Array α :=
  insertionSortLoop arr 0
```

검사 코드가 실제로 작동하는지 확인하려면 두 가지를 고려해야 한다. 첫째, Lean 컴파일러는 모든 인수를 컴파일 시점에 알 수 있는 함수 호출을 적극적으로 최적화한다. 큰 배열에 {anchorName InstrumentedInsertionSort (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`insertionSort`를 적용하는 프로그램만으로는 부족하다. 컴파일된 코드에는 이미 정렬된 배열 하나만 상수로 남을 수 있기 때문이다. 정렬 과정이 사라지지 않게 하는 가장 쉬운 방법은 {anchorName getLines (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`stdin`에서 배열을 읽는 것이다. 둘째, 컴파일러는 쓰이지 않는 코드도 제거한다. {kw}`let`을 더 적더라도 {kw}`let`으로 바인딩한 변수를 쓰지 않으면 실행 중인 코드에서 참조가 늘어난다는 보장이 없다. 추가한 참조가 사라지지 않으려면 실제로 어딘가에서 그 참조를 써야 한다.

먼저 표준 입력에서 텍스트를 한 줄씩 읽어 배열을 만드는 {anchorName getLines (module := Examples.ProgramsProofs.InstrumentedInsertionSort)}`getLines`를 작성하자.
```anchor getLines (module := Examples.ProgramsProofs.InstrumentedInsertionSort)
def getLines : IO (Array String) := do
  let stdin ← IO.getStdin
  let mut lines : Array String := #[]
  let mut currLine ← stdin.getLine
  while !currLine.isEmpty do
     -- Drop trailing newline:
    lines := lines.push (currLine.dropEnd 1).copy
    currLine ← stdin.getLine
  pure lines
```
{anchorName various (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`IO.FS.Stream.getLine`은 끝의 줄바꿈 문자까지 포함한 한 줄 전체를 반환한다. 파일 끝에 도달하면 {anchorTerm mains (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`""`을 반환한다.

다음으로 {anchorName main (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`main`에서 실행할 함수를 두 가지 작성한다. 두 함수 모두 표준 입력에서 정렬할 배열을 읽으므로 컴파일 시점에 {anchorName mains (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`insertionSort` 호출이 반환값으로 대체되지 않는다. 또 두 함수 모두 콘솔에 결과를 출력하므로 {anchorName insertionSort}`insertionSort` 호출 자체도 제거되지 않는다. 한 함수는 정렬한 배열만 출력하고, 다른 함수는 정렬한 배열과 원래 배열을 모두 출력한다. 두 번째 함수를 실행하면 {anchorName names}`Array.swap`이 새 배열을 할당해야 했다는 경고가 나와야 한다.
```anchor mains (module := Examples.ProgramsProofs.InstrumentedInsertionSort)
def mainUnique : IO Unit := do
  let lines ← getLines
  for line in insertionSort lines do
    IO.println line

def mainShared : IO Unit := do
  let lines ← getLines
  IO.println "--- Sorted lines: ---"
  for line in insertionSort lines do
    IO.println line

  IO.println ""
  IO.println "--- Original data: ---"
  for line in lines do
    IO.println line
```

실제 {anchorName main (module:=Examples.ProgramsProofs.InstrumentedInsertionSort)}`main`은 명령줄 인수에 따라 두 동작 중 하나를 고르기만 한다.
```anchor main (module := Examples.ProgramsProofs.InstrumentedInsertionSort)
def main (args : List String) : IO UInt32 := do
  match args with
  | ["--shared"] => mainShared; pure 0
  | ["--unique"] => mainUnique; pure 0
  | _ =>
    IO.println "Expected either \"--shared\" or \"--unique\""
    pure 1
```

인수 없이 실행하면 예상한 대로 사용법이 출력된다.
```interaction «sort-sharing» "sort-demo"
{ command := "sort",
  script := #[
    .expect "Expected either \"--shared\" or \"--unique\"",
    .exitCode 1] }
---
$ sort
< Expected either "--shared" or "--unique"
```

{lit}`test-data` 파일에는 다음 암석 이름이 들어 있다.
```file «sort-sharing» "sort-demo/test-data"
schist
feldspar
diorite
pumice
obsidian
shale
gneiss
marble
flint
```

배열 공유를 검사하도록 만든 삽입 정렬로 이 이름들을 정렬하면 알파벳순으로 출력된다.
```commands «sort-sharing» "sort-demo"
$ sort --unique < test-data
diorite
feldspar
flint
gneiss
marble
obsidian
pumice
schist
shale
```

반면 원래 배열의 참조를 유지하는 버전에서는 첫 번째 {anchorName names}`Array.swap` 호출 때 {lit}`stderr`에 {lit}`shared RC array to swap`라는 알림이 출력된다.
```commands «sort-sharing» "sort-demo"
$ sort --shared < test-data
--- Sorted lines: ---
diorite
feldspar
flint
gneiss
marble
obsidian
pumice
schist
shale

--- Original data: ---
schist
feldspar
diorite
pumice
obsidian
shale
gneiss
marble
flint
shared RC array to swap
```
{lit}`shared RC` 알림이 한 번만 나왔으므로 배열도 딱 한 번 복사되었다. {anchorName names}`Array.swap` 호출로 생긴 복사본에는 참조가 하나뿐이라 더 복사할 필요가 없다. 명령형 언어에서는 배열을 참조로 전달하기 전에 명시적으로 복사하는 일을 잊으면 찾기 어려운 버그가 생길 수 있다. {lit}`sort --shared`를 실행할 때는 Lean 프로그램의 순수 함수형 의미를 보존하는 데 필요한 만큼만 복사한다.


# 제자리 갱신을 활용하는 다른 경우
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Insertion-Sort-and-Array-Mutation--Other-Opportunities-for-Mutation"
%%%

참조가 하나뿐일 때 복사 대신 제자리 갱신을 하는 것은 배열 갱신 연산에만 해당하는 이야기가 아니다. Lean은 참조 수가 곧 0이 될 생성자도 ‘재활용’하려고 한다. 새 데이터를 할당하는 대신 기존 공간을 다시 쓰는 것이다. 예를 들어 {anchorName names}`List.map`은 어느 곳에서도 변화를 관찰할 수 없다면 연결 리스트를 제자리에서 수정한다. Lean 코드에서 자주 실행하는 반복문을 최적화할 때 가장 중요한 일 중 하나는 수정할 데이터를 여러 곳에서 참조하고 있지 않은지 확인하는 것이다.

# 연습문제
%%%
tag := "insertion-sort-exercises"
%%%


 * 배열을 뒤집는 함수를 작성하라. 입력 배열의 참조 수가 1일 때 새 배열을 할당하지 않는지 시험하라.

 * 배열에 대한 병합 정렬 또는 퀵 정렬을 구현하라. 구현한 함수가 종료한다는 사실을 증명하고 예상보다 많은 배열을 할당하지 않는지 시험하라. 쉽지 않은 문제다!
