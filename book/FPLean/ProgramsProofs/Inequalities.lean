module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.Inequalities"

#doc (Manual) "부등식 더 알아보기" =>
%%%
tag := "more-inequalities"
file := "More-Inequalities"
%%%

{anchorName ArrayMapHelperOk (module:=Examples.ProgramsProofs.Arrays)}`arrayMapHelper`와 {anchorName ArrayFindHelper (module:=Examples.ProgramsProofs.Arrays)}`findHelper`가 종료한다는 사실은 Lean의 자동 증명 기능만으로 확인할 수 있었다. 재귀 호출마다 값이 줄어드는 식만 알려 주면 충분했다. 하지만 자동화가 만능은 아니다. Lean이 증명을 끝내도록 사람이 도와주어야 할 때도 많다.

# 병합 정렬
%%%
tag := "merge-sort"
%%%


{moduleName}`List`의 병합 정렬은 종료성을 증명하기가 그리 간단하지 않은 함수의 한 예다. 병합 정렬은 두 단계로 이루어진다. 먼저 리스트를 둘로 나누고 각각을 병합 정렬로 정렬한다. 그런 다음 정렬된 두 리스트를 하나의 더 큰 정렬된 리스트로 합치는 함수로 두 결과를 병합한다. 기저 사례는 빈 리스트와 원소가 하나뿐인 리스트다. 둘 다 이미 정렬된 것으로 본다.

정렬된 두 리스트를 병합할 때는 두 가지 경우를 생각하면 된다.
 1. 어느 한쪽이 빈 리스트라면 다른 쪽 리스트가 결과다.
 2. 둘 다 비어 있지 않으면 두 리스트의 머리를 비교한다. 작은 쪽을 먼저 결과에 넣고, 양쪽에 남은 원소들을 병합한 결과를 그 뒤에 잇는다.

이 함수는 어느 한 리스트에 대한 구조적 재귀로 볼 수 없다. 호출할 때마다 두 리스트 중 한쪽에서 원소를 하나 제거하므로 재귀는 끝나지만, 어느 쪽에서 제거할지는 호출마다 달라질 수 있다. Lean은 내부적으로 이 사실을 이용해 종료성을 증명한다.

```anchor merge
def merge [Ord α] (xs : List α) (ys : List α) : List α :=
  match xs, ys with
  | [], _ => ys
  | _, [] => xs
  | x'::xs', y'::ys' =>
    match Ord.compare x' y' with
    | .lt | .eq => x' :: merge xs' (y' :: ys')
    | .gt => y' :: merge (x'::xs') ys'
```


리스트를 둘로 나누는 간단한 방법은 입력 리스트의 원소를 두 출력 리스트에 번갈아 넣는 것이다.

```anchor splitList
def splitList (lst : List α) : (List α × List α) :=
  match lst with
  | [] => ([], [])
  | x :: xs =>
    let (a, b) := splitList xs
    (x :: b, a)
```
이렇게 리스트를 나누는 함수는 구조적 재귀를 따른다.

병합 정렬에서는 먼저 기저 사례인지 검사한다. 기저 사례이면 입력 리스트를 그대로 반환한다. 그렇지 않으면 입력을 둘로 나누고 각각을 정렬한 뒤 그 결과를 병합한다.
```anchor mergeSortNoTerm
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    merge (mergeSort halves.fst) (mergeSort halves.snd)
```
{anchorTerm mergeSortNoTerm}`xs.length < 2`를 검사하는 {kw}`if`가 도입한 가정 {anchorName mergeSortNoTerm}`h`에 따르면 이 분기에는 원소가 둘 이상인 리스트가 들어올 수 없다. Lean의 패턴 매칭 컴파일러도 이를 알아보므로 누락된 경우가 있다는 오류는 발생하지 않는다. 그러나 이 프로그램이 언제나 종료하더라도 구조적 재귀는 아니며, Lean은 감소하는 척도를 자동으로 찾지 못한다.
```anchorError mergeSortNoTerm
fail to show termination for
  mergeSort
with errors
failed to infer structural recursion:
Not considering parameter α of mergeSort:
  it is unchanged in the recursive calls
Not considering parameter #2 of mergeSort:
  it is unchanged in the recursive calls
Cannot use parameter xs:
  failed to eliminate recursive application
    mergeSort halves.fst


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
            xs #1
1) 70:11-31  ?  ?
2) 70:34-54  _  _

#1: xs.length

Please use `termination_by` to specify a decreasing measure.
```
종료하는 이유는 원소가 둘 이상인 리스트를 {anchorName mergeSortNoTerm}`splitList`에 전달하면 두 결과 리스트가 모두 입력보다 짧기 때문이다. 따라서 {anchorTerm mergeSortNoTerm}`halves.fst`와 {anchorTerm mergeSortNoTerm}`halves.snd`는 모두 {anchorName mergeSortNoTerm}`xs`보다 길이가 작다. 이를 {kw}`termination_by` 절로 표현할 수 있다.
```anchor mergeSortGottaProveIt
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    merge (mergeSort halves.fst) (mergeSort halves.snd)
termination_by xs.length
```
이 절을 추가하면 오류 메시지가 바뀐다. 이제 Lean은 구조적 재귀가 아니라는 설명 대신 {lit}`(splitList xs).fst.length < xs.length`을 자동으로 증명하지 못했다고 알려 준다.
```anchorError mergeSortGottaProveIt
failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
α : Type u_1
xs : List α
h : ¬xs.length < 2
halves : List α × List α := splitList xs
⊢ (splitList xs).fst.length < xs.length
```

# 리스트를 나누면 길이가 줄어든다
%%%
tag := "splitting-shortens"
%%%

{lit}`(splitList xs).snd.length < xs.length`도 증명해야 한다. {anchorName splitList}`splitList`는 원소를 두 리스트에 번갈아 넣으므로 두 명제를 한꺼번에 증명하는 편이 가장 쉽다. 그러면 {anchorName splitList}`splitList`를 구현한 알고리즘의 구조를 따라 증명할 수 있다. 즉 {anchorTerm splitList_shorter_bad_ty}`∀(lst : List α), (splitList lst).fst.length < lst.length ∧ (splitList lst).snd.length < lst.length`를 증명하면 된다.

그런데 이 명제는 거짓이다. 예를 들어 {anchorTerm splitListEmpty}`splitList []`의 결과는 {anchorTerm splitListEmpty}`([], [])`이다. 두 출력 리스트의 길이는 모두 {anchorTerm ArrayMap (module:=Examples.ProgramsProofs.Arrays)}`0`이고, 이는 입력 리스트의 길이 {anchorTerm ArrayMap (module:=Examples.ProgramsProofs.Arrays)}`0`보다 작지 않다. 마찬가지로 {anchorTerm splitListOne}`splitList ["basalt"]`의 결과는 {anchorTerm splitListOne}`(["basalt"], [])`이며, {anchorTerm splitListOne}`["basalt"]`는 {anchorTerm splitListOne}`["basalt"]`보다 짧지 않다. 반면 {anchorTerm splitListTwo}`splitList ["basalt", "granite"]`의 결과는 {anchorTerm splitListTwo}`(["basalt"], ["granite"])`이며 이때는 두 출력 리스트 모두 입력보다 짧다.

출력 리스트의 길이는 언제나 입력 리스트의 길이 이하이지만, 두 출력 리스트가 모두 입력보다 엄밀히 짧으려면 입력에 원소가 두 개 이상 있어야 한다. 우선 ‘이하’라는 명제를 증명한 다음 ‘미만’이라는 명제로 확장하는 것이 가장 쉽다. 먼저 정리를 서술하자.
```anchor splitList_shorter_le0
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  skip
```
```anchorError splitList_shorter_le0
unsolved goals
α : Type u_1
lst : List α
⊢ (splitList lst).fst.length ≤ lst.length ∧ (splitList lst).snd.length ≤ lst.length
```
{anchorName splitList}`splitList`는 리스트에 대한 구조적 재귀 함수이므로 귀납법으로 증명하자. {anchorName splitList}`splitList`의 구조적 재귀는 귀납 증명에 정확히 들어맞는다. 귀납법의 기초 단계는 재귀의 기저 사례에, 귀납 단계는 재귀 호출에 대응한다. {kw}`induction` 택틱을 쓰면 목표가 두 개 생긴다.
```anchor splitList_shorter_le1a
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => skip
  | cons x xs ih => skip
```
```anchorError splitList_shorter_le1a
unsolved goals
case nil
α : Type u_1
⊢ (splitList []).fst.length ≤ [].length ∧ (splitList []).snd.length ≤ [].length
```
```anchorError splitList_shorter_le1b
unsolved goals
case cons
α : Type u_1
x : α
xs : List α
ih : (splitList xs).fst.length ≤ xs.length ∧ (splitList xs).snd.length ≤ xs.length
⊢ (splitList (x :: xs)).fst.length ≤ (x :: xs).length ∧ (splitList (x :: xs)).snd.length ≤ (x :: xs).length
```

{anchorName splitList_shorter_le2}`nil`의 경우에는 단순화기에 {anchorName splitList}`splitList`의 정의를 펼치도록 지정하면 목표가 해결된다. 빈 리스트의 길이는 빈 리스트의 길이 이하이기 때문이다. 마찬가지로 {anchorName splitList_shorter_le2}`cons`의 경우에도 {anchorName splitList}`splitList`의 정의를 사용해 단순화하면 목표에 나타난 길이를 {anchorName various}`Nat.succ`가 감싼다.
```anchor splitList_shorter_le2
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => simp [splitList]
  | cons x xs ih =>
    simp [splitList]
```
```anchorError splitList_shorter_le2
unsolved goals
case cons
α : Type u_1
x : α
xs : List α
ih : (splitList xs).fst.length ≤ xs.length ∧ (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).snd.length ≤ xs.length ∧ (splitList xs).fst.length ≤ xs.length + 1
```
입력 리스트와 첫 번째 출력 리스트의 길이를 계산할 때 모두 {anchorName various}`List.length`가 리스트 {anchorTerm splitList}`x :: xs`의 머리를 하나 소비하고, 그 자리에 {anchorName various}`Nat.succ` 하나를 붙이기 때문이다.

Lean에서 {anchorTerm various}`A ∧ B`는 {anchorTerm various}`And A B`의 약칭이다. {anchorName And}`And`는 {anchorTerm And}`Prop` 유니버스에 속하는 구조체 타입이다.

```anchor And
structure And (a b : Prop) : Prop where
  intro ::
  left : a
  right : b
```
즉 {anchorTerm various}`A ∧ B`의 증명은 {anchorName AndUse}`And.intro`에 두 인수를 전달해 구성한다. {anchorName And}`left` 필드에는 {anchorName AndUse}`A`의 증명을, {anchorName And}`right` 필드에는 {anchorName AndUse}`B`의 증명을 전달한다.

{kw}`cases` 택틱은 데이터 타입의 생성자나 명제의 증명이 취할 수 있는 형태를 하나씩 나누어 다룬다. 재귀가 없는 {kw}`match` 식에 대응한다. 프로그램의 패턴 매칭이 구조체의 필드를 꺼내 쓸 수 있게 하듯이, {kw}`cases`를 구조체에 적용하면 구조체를 분해해 필드마다 가정을 하나씩 추가한다. 구조체에는 생성자가 하나뿐이므로 구조체에 {kw}`cases`를 적용해도 목표의 수가 늘어나지 않는다.

{anchorName splitList_shorter_le3}`ih`는 {lit}`List.length (splitList xs).fst ≤ List.length xs ∧ List.length (splitList xs).snd ≤ List.length xs`의 증명이므로 {anchorTerm splitList_shorter_le3}`cases ih`를 실행하면 {lit}`List.length (splitList xs).fst ≤ List.length xs`이라는 가정과 {lit}`List.length (splitList xs).snd ≤ List.length xs`이라는 가정이 생긴다.
```anchor splitList_shorter_le3
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => simp [splitList]
  | cons x xs ih =>
    simp [splitList]
    cases ih
```
```anchorError splitList_shorter_le3
unsolved goals
case cons.intro
α : Type u_1
x : α
xs : List α
left✝ : (splitList xs).fst.length ≤ xs.length
right✝ : (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).snd.length ≤ xs.length ∧ (splitList xs).fst.length ≤ xs.length + 1
```

증명할 목표 역시 {anchorName AndUse}`And`이므로 {kw}`constructor` 택틱으로 {anchorName AndUse}`And.intro`를 적용할 수 있다. 그러면 생성자의 인수마다 목표가 하나씩 생긴다.
```anchor splitList_shorter_le4
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => simp [splitList]
  | cons x xs ih =>
    simp [splitList]
    cases ih
    constructor
```
```anchorError splitList_shorter_le4
unsolved goals
case cons.intro.left
α : Type u_1
x : α
xs : List α
left✝ : (splitList xs).fst.length ≤ xs.length
right✝ : (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).snd.length ≤ xs.length

case cons.intro.right
α : Type u_1
x : α
xs : List α
left✝ : (splitList xs).fst.length ≤ xs.length
right✝ : (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).fst.length ≤ xs.length + 1
```

{anchorTerm splitList_shorter_le5}`left` 목표는 {lit}`left✝` 가정과 같으므로 {kw}`assumption` 택틱으로 해결한다.
```anchor splitList_shorter_le5
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => simp [splitList]
  | cons x xs ih =>
    simp [splitList]
    cases ih
    constructor
    case left => assumption
```
```anchorError splitList_shorter_le5
unsolved goals
case cons.intro.right
α : Type u_1
x : α
xs : List α
left✝ : (splitList xs).fst.length ≤ xs.length
right✝ : (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).fst.length ≤ xs.length + 1
```


{anchorTerm splitList_shorter_le}`right` 목표는 {lit}`right✝` 가정과 비슷하지만 입력 리스트의 길이에만 {anchorTerm le_succ_of_le}`+ 1`이 붙었다. 이제 이 부등식이 성립한다는 것을 증명해 보자.

## 큰 쪽에 1 더하기
%%%
tag := "le-succ-of-le"
%%%

{anchorName splitList_shorter_le}`splitList_shorter_le`의 증명에 필요한 부등식은 {anchorTerm le_succ_of_le_statement}`∀(n m : Nat), n ≤ m → n ≤ m + 1`이다. {anchorTerm le_succ_of_le_statement}`n ≤ m`라는 가정에는 사실상 {anchorName le_succ_of_le_statement}`n`과 {anchorName le_succ_of_le_statement}`m`의 차이가 {anchorName le_succ_of_le_apply}`Nat.le.step` 생성자의 개수로 기록되어 있다. 따라서 기초 단계에서 {anchorName le_succ_of_le_apply}`Nat.le.step`을 하나 더 붙이면 된다.

먼저 정리를 서술한다.
```anchor le_succ_of_le0
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  skip
```
```anchorError le_succ_of_le0
unsolved goals
n m : Nat
⊢ n ≤ m → n ≤ m + 1
```

첫 단계는 {anchorTerm le_succ_of_le1}`n ≤ m`라는 가정을 도입하면서 이름을 붙이는 것이다.
```anchor le_succ_of_le1
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
```
```anchorError le_succ_of_le1
unsolved goals
n m : Nat
h : n ≤ m
⊢ n ≤ m + 1
```

이 가정에 대한 귀납법으로 증명한다.
```anchor le_succ_of_le2a
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => skip
  | step _ ih => skip
```
{anchorName le_succ_of_le2a}`refl`의 경우에는 {lit}`n = m`이므로 목표는 {lit}`n ≤ n + 1`를 증명하는 것이다.
```anchorError le_succ_of_le2a
unsolved goals
case refl
n m : Nat
⊢ n ≤ n + 1
```
{anchorName le_succ_of_le2b}`step`의 경우에는 {anchorTerm le_succ_of_le2b}`n ≤ m`라는 가정 아래 {anchorTerm le_succ_of_le2b}`n ≤ m + 1`을 증명해야 한다.
```anchorError le_succ_of_le2b
unsolved goals
case step
n m m✝ : Nat
a✝ : n.le m✝
ih : n ≤ m✝ + 1
⊢ n ≤ m✝.succ + 1
```

{anchorName le_succ_of_le3}`refl`의 경우에는 {anchorName le_succ_of_le3}`step` 생성자를 적용할 수 있다.
```anchor le_succ_of_le3
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => constructor
  | step _ ih => skip
```
```anchorError le_succ_of_le3
unsolved goals
case refl
n m : Nat
⊢ n.le n
```
{anchorName Nat.le_ctors}`step`을 적용한 뒤 {anchorName Nat.le_ctors}`refl`을 쓰면 {anchorName le_succ_of_le4}`step`의 경우에 대한 목표만 남는다.
```anchor le_succ_of_le4
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => constructor; constructor
  | step _ ih => skip
```
```anchorError le_succ_of_le4
unsolved goals
case step
n m m✝ : Nat
a✝ : n.le m✝
ih : n ≤ m✝ + 1
⊢ n ≤ m✝.succ + 1
```

귀납 단계에서는 {anchorName Nat.le_ctors}`step` 생성자를 적용하면 목표가 귀납 가정과 같아진다.
```anchor le_succ_of_le5
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => constructor; constructor
  | step _ ih => constructor
```
```anchorError le_succ_of_le5
unsolved goals
case step
n m m✝ : Nat
a✝ : n.le m✝
ih : n ≤ m✝ + 1
⊢ n.le (m✝ + 1)
```

완성된 증명은 다음과 같다.

```anchor le_succ_of_le
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => constructor; constructor
  | step => constructor; assumption
```

내부에서 어떤 일이 일어나는지 드러내려면 {kw}`apply`와 {kw}`exact`로 적용할 생성자를 직접 지정할 수 있다. {kw}`apply`는 반환 타입이 현재 목표와 일치하는 함수나 생성자를 적용해 목표를 해결하고, 제공하지 않은 인수마다 새 목표를 만든다. 반면 {kw}`exact`는 새 목표가 조금이라도 필요하면 실패한다.

```anchor le_succ_of_le_apply
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1 := by
  intro h
  induction h with
  | refl => apply Nat.le.step; exact Nat.le.refl
  | step _ ih => apply Nat.le.step; exact ih
```

택틱 골프로 증명을 줄일 수도 있다.

```anchor le_succ_of_le_golf
theorem Nat.le_succ_of_le (h : n ≤ m) : n ≤ m + 1:= by
  induction h <;> repeat (first | constructor | assumption)
```
이 짧은 스크립트는 {kw}`induction`이 만든 두 목표를 모두 {anchorTerm le_succ_of_le_golf}`repeat (first | constructor | assumption)`로 처리한다. {lit}`first | T1 | T2 | ... | Tn`은 {lit}`T1`부터 {lit}`Tn`까지 차례로 시도해 처음 성공한 택틱을 쓰라는 뜻이다. 따라서 {anchorTerm le_succ_of_le_golf}`repeat (first | constructor | assumption)`은 생성자를 적용할 수 있는 동안 계속 적용하고, 더 적용할 수 없으면 가정으로 목표를 해결해 본다.

선형 산술을 다루는 풀이기를 내장한 {tactic}`grind`를 쓰면 증명을 더 줄일 수 있다.

```anchor le_succ_of_le_grind
theorem Nat.le_succ_of_le (h : n ≤ m) : n ≤ m + 1:= by
  grind
```

끝으로 증명을 재귀 함수로도 작성할 수 있다.

```anchor le_succ_of_le_recursive
theorem Nat.le_succ_of_le : n ≤ m → n ≤ m + 1
  | .refl => .step .refl
  | .step h => .step (Nat.le_succ_of_le h)
```

어떤 증명 방식이 알맞은지는 상황에 따라 다르다. 초보자가 읽을 코드이거나 증명의 각 단계가 이해의 실마리를 준다면 상세한 택틱 스크립트가 유용하다. 자동화를 많이 활용한 짧은 스크립트는 대개 유지 보수가 쉽다. 정의나 데이터 타입이 조금 바뀌어도 자동화가 유연하게 대응해 증명이 여전히 작동하는 경우가 많기 때문이다. 재귀 함수는 보통 수학적 증명으로 읽기도, 유지 보수하기도 더 어렵다. 다만 대화형 정리 증명을 처음 배우는 프로그래머에게는 익숙한 프로그래밍과 증명을 연결해 준다.

## 증명 마무리하기
%%%
tag := "finishing-splitList-shorter-proof"
%%%

두 보조 정리를 증명했으므로 이제 {anchorName splitList_shorter_le5}`splitList_shorter_le`의 나머지 부분은 금방 마칠 수 있다. 현재 증명 상태에는 목표가 하나 남아 있다.
```anchorError splitList_shorter_le5
unsolved goals
case cons.intro.right
α : Type u_1
x : α
xs : List α
left✝ : (splitList xs).fst.length ≤ xs.length
right✝ : (splitList xs).snd.length ≤ xs.length
⊢ (splitList xs).fst.length ≤ xs.length + 1
```

{anchorName splitList_shorter_le}`Nat.le_succ_of_le`와 가정 {lit}`right✝`을 함께 쓰면 증명이 끝난다.

```anchor splitList_shorter_le
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  induction lst with
  | nil => simp [splitList]
  | cons x xs ih =>
    simp [splitList]
    cases ih
    constructor
    case left => assumption
    case right =>
      apply Nat.le_succ_of_le
      assumption
```

이제 병합 정렬의 종료성을 증명할 때 실제로 필요한 정리로 돌아가자. 원소가 두 개 이상인 리스트를 나누면 결과 리스트 두 개가 모두 입력 리스트보다 짧다는 정리다.
```anchor splitList_shorter_start
theorem splitList_shorter (lst : List α) (_ : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length ∧
      (splitList lst).snd.length < lst.length := by
  skip
```
```anchorError splitList_shorter_start
unsolved goals
α : Type u_1
lst : List α
x✝ : lst.length ≥ 2
⊢ (splitList lst).fst.length < lst.length ∧ (splitList lst).snd.length < lst.length
```
택틱 스크립트에서도 프로그램에서처럼 패턴 매칭을 쓸 수 있다. {anchorName splitList_shorter_1}`lst`에는 원소가 적어도 두 개 있으므로 {kw}`match`로 그 두 원소를 꺼낼 수 있다. 이때 의존 패턴 매칭을 통해 타입도 구체화된다.
```anchor splitList_shorter_1
theorem splitList_shorter (lst : List α) (_ : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length ∧
      (splitList lst).snd.length < lst.length := by
  match lst with
  | x :: y :: xs =>
    skip
```
```anchorError splitList_shorter_1
unsolved goals
α : Type u_1
lst : List α
x y : α
xs : List α
x✝ : (x :: y :: xs).length ≥ 2
⊢ (splitList (x :: y :: xs)).fst.length < (x :: y :: xs).length ∧
  (splitList (x :: y :: xs)).snd.length < (x :: y :: xs).length
```
{anchorName splitList}`splitList`의 정의로 단순화하면 {anchorName splitList_shorter_2}`x`와 {anchorName splitList_shorter_2}`y`가 사라지고 리스트 길이를 계산한 식에 각각 {anchorTerm le_succ_of_le}`+ 1`이 붙는다.
```anchor splitList_shorter_2
theorem splitList_shorter (lst : List α) (_ : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length ∧
      (splitList lst).snd.length < lst.length := by
  match lst with
  | x :: y :: xs =>
    simp [splitList]
```
```anchorError splitList_shorter_2
unsolved goals
α : Type u_1
lst : List α
x y : α
xs : List α
x✝ : (x :: y :: xs).length ≥ 2
⊢ (splitList xs).fst.length < xs.length + 1 ∧ (splitList xs).snd.length < xs.length + 1
```
{anchorTerm splitList_shorter_2b}`simp` 대신 {anchorTerm splitList_shorter_2b}`simp +arith`을 쓰면 이렇게 붙은 {anchorTerm le_succ_of_le}`+ 1`이 사라진다. {anchorTerm splitList_shorter_2b}`simp +arith`은 {anchorTerm Nat.lt_imp}`n + 1 < m + 1`이면 {anchorTerm Nat.lt_imp}`n < m`라는 사실을 이용하기 때문이다.
```anchor splitList_shorter_2b
theorem splitList_shorter (lst : List α) (_ : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length ∧
      (splitList lst).snd.length < lst.length := by
  match lst with
  | x :: y :: xs =>
    simp +arith [splitList]
```
```anchorError splitList_shorter_2b
unsolved goals
α : Type u_1
lst : List α
x y : α
xs : List α
x✝ : (x :: y :: xs).length ≥ 2
⊢ (splitList xs).fst.length ≤ xs.length ∧ (splitList xs).snd.length ≤ xs.length
```
이제 목표가 {anchorName splitList_shorter}`splitList_shorter_le`와 일치하므로 이 정리로 증명을 마무리할 수 있다.

```anchor splitList_shorter
theorem splitList_shorter (lst : List α) (_ : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length ∧
      (splitList lst).snd.length < lst.length := by
  match lst with
  | x :: y :: xs =>
    simp +arith [splitList]
    apply splitList_shorter_le
```

그 결과로 얻은 {anchorName AndUse}`And`에서 {anchorName mergeSort}`mergeSort`의 종료성 증명에 필요한 두 사실을 각각 꺼낼 수 있다.

```anchor splitList_shorter_sides
theorem splitList_shorter_fst (lst : List α) (h : lst.length ≥ 2) :
    (splitList lst).fst.length < lst.length :=
  splitList_shorter lst h |>.left

theorem splitList_shorter_snd (lst : List α) (h : lst.length ≥ 2) :
    (splitList lst).snd.length < lst.length :=
  splitList_shorter lst h |>.right
```

## 더 간단한 증명
%%%
tag := "splitList-shorter-le-simpler-proof"
%%%


:::paragraph
보통의 귀납법 대신 함수적 귀납법으로 {anchorName splitList_shorter_le_funInd1}`splitList_shorter_le`를 증명할 수도 있다. 그러면 {anchorName splitList}`splitList`의 각 분기에 해당하는 경우가 하나씩 생긴다.
```anchor splitList_shorter_le_funInd1
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  fun_induction splitList with
  | case1 => skip
  | case2 x xs a b splitEq ih => skip
```
첫 번째 경우는 {anchorName splitList}`splitList`의 기저 사례와 일치한다. {anchorName splitList}`splitList`를 적용한 두 식이 _모두_ 첫 번째 분기의 결과로 바뀌었다.
```anchorError splitList_shorter_le_funInd1
unsolved goals
case case1
α : Type u_1
⊢ ([], []).fst.length ≤ [].length ∧ ([], []).snd.length ≤ [].length
```
두 번째 경우는 {anchorName splitList}`splitList`의 재귀 분기에 해당한다. 귀납 가정뿐 아니라 {anchorName splitList}`splitList`의 {anchorTerm splitList}`let`에서 정의한 값도 가정에 기록되어 있다.
```anchorError splitList_shorter_le_funInd1
unsolved goals
case case2
α : Type u_1
x : α
xs a b : List α
splitEq : splitList xs = (a, b)
ih : (splitList xs).fst.length ≤ xs.length ∧ (splitList xs).snd.length ≤ xs.length
⊢ (x :: b, a).fst.length ≤ (x :: xs).length ∧ (x :: b, a).snd.length ≤ (x :: xs).length
```
:::

두 번째 경우가 다소 복잡해 보여도 증명을 완성하는 데 필요한 정보는 이미 모두 있다. 실제로 {tactic}`grind`는 두 목표를 곧바로 증명한다.
```anchor splitList_shorter_le_funInd2
theorem splitList_shorter_le (lst : List α) :
    (splitList lst).fst.length ≤ lst.length ∧
      (splitList lst).snd.length ≤ lst.length := by
  fun_induction splitList <;> grind
```

# 병합 정렬의 종료성
%%%
tag := "merge-sort-terminates"
%%%

병합 정렬에는 재귀 호출이 두 개 있다. {anchorName splitList}`splitList`가 반환하는 두 부분 리스트 각각을 인수로 호출한다. 어느 호출에서든 전달하는 리스트가 입력 리스트보다 짧다는 증명이 필요하다. 종료성 증명은 대개 두 단계로 나누면 편리하다. 먼저 어떤 명제가 주어지면 Lean이 종료성을 확인할 수 있는지 적어 보고, 그다음 그 명제를 증명한다. 그렇지 않으면 애써 증명을 마친 다음에야 그 명제로는 재귀 호출의 입력이 더 작다는 사실을 보일 수 없다는 것을 알게 될 수 있다.

{lit}`sorry` 택틱은 거짓인 목표까지도 증명한 것으로 처리한다. 실제로 사용할 코드나 완성된 증명을 위한 택틱은 아니지만, 증명이나 프로그램의 윤곽을 미리 잡을 때 편리하다. {lit}`sorry`를 사용한 정의나 정리에는 경고가 붙는다.

{anchorName mergeSortSorry}`mergeSort`의 종료성 증명을 {lit}`sorry`를 써서 대략 작성해 보자. Lean이 증명하지 못한 목표를 복사해 {kw}`have` 식에 넣으면 된다. Lean에서 {kw}`have`는 {kw}`let`과 비슷하지만 {kw}`have`에서는 이름을 생략할 수 있다. 보통 {kw}`let`은 쓸모 있는 값에 이름을 붙일 때 쓴다. {kw}`have`는 지역적으로 명제를 증명해 둘 때 쓴다. 이렇게 해 두면 배열 조회가 범위 안에 있거나 함수가 종료한다는 증거를 찾을 때 Lean이 그 명제를 이용할 수 있다.
```anchor mergeSortSorry
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    have : halves.fst.length < xs.length := by
      sorry
    have : halves.snd.length < xs.length := by
      sorry
    merge (mergeSort halves.fst) (mergeSort halves.snd)
termination_by xs.length
```
경고는 {anchorName mergeSortSorry}`mergeSort`라는 이름에 표시된다.
```anchorWarning mergeSortSorry
declaration uses `sorry`
```
오류가 없으므로 제시한 명제들만 증명하면 종료성을 보이기에 충분하다.

먼저 보조 정리들을 적용해 보자.
```anchor mergeSortNeedsGte
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    have : halves.fst.length < xs.length := by
      apply splitList_shorter_fst
    have : halves.snd.length < xs.length := by
      apply splitList_shorter_snd
    merge (mergeSort halves.fst) (mergeSort halves.snd)
termination_by xs.length
```
두 증명 모두 실패한다. {anchorName mergeSortNeedsGte}`splitList_shorter_fst`와 {anchorName mergeSortNeedsGte}`splitList_shorter_snd` 모두 {anchorTerm mergeSortGteStarted}`xs.length ≥ 2`라는 증명이 필요하기 때문이다.
```anchorError mergeSortNeedsGte
unsolved goals
α : Type ?u.3
inst✝ : Ord α
xs : List α
h : ¬xs.length < 2
halves : List α × List α := ⋯
⊢ xs.length ≥ 2
```
이 사실만 있으면 증명을 마칠 수 있는지 확인하려면 {lit}`sorry`로 이 사실을 추가한 뒤 오류가 발생하는지 살펴본다.
```anchor mergeSortGteStarted
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    have : xs.length ≥ 2 := by sorry
    have : halves.fst.length < xs.length := by
      apply splitList_shorter_fst
      assumption
    have : halves.snd.length < xs.length := by
      apply splitList_shorter_snd
      assumption
    merge (mergeSort halves.fst) (mergeSort halves.snd)
termination_by xs.length
```
이번에도 경고만 나온다.
```anchorWarning mergeSortGteStarted
declaration uses `sorry`
```

쓸 만한 가정이 하나 있다. {kw}`if`에서 얻은 {lit}`h : ¬List.length xs < 2`이다. {anchorTerm mergeSort}`xs.length < 2`가 성립하지 않으면 {anchorTerm mergeSort}`xs.length ≥ 2`임은 분명하다. {anchorTerm mergeSort}`grind` 택틱으로 이 목표를 해결하면 프로그램이 완성된다.

```anchor mergeSort
def mergeSort [Ord α] (xs : List α) : List α :=
  if h : xs.length < 2 then
    match xs with
    | [] => []
    | [x] => [x]
  else
    let halves := splitList xs
    have : xs.length ≥ 2 := by
      grind
    have : halves.fst.length < xs.length := by
      apply splitList_shorter_fst
      assumption
    have : halves.snd.length < xs.length := by
      apply splitList_shorter_snd
      assumption
    merge (mergeSort halves.fst) (mergeSort halves.snd)
termination_by xs.length
```

몇 가지 예제에 함수를 적용해 볼 수 있다.
```anchor mergeSortRocks
#eval mergeSort ["soapstone", "geode", "mica", "limestone"]
```
```anchorInfo mergeSortRocks
["geode", "limestone", "mica", "soapstone"]
```
```anchor mergeSortNumbers
#eval mergeSort [5, 3, 22, 15]
```
```anchorInfo mergeSortNumbers
[3, 5, 15, 22]
```

# 뺄셈을 반복해 나누기
%%%
tag := "division-as-iterated-subtraction"
%%%

곱셈을 덧셈의 반복으로, 거듭제곱을 곱셈의 반복으로 볼 수 있듯이 나눗셈도 뺄셈의 반복으로 이해할 수 있다. {ref "recursive-functions"}[이 책에서 재귀 함수를 처음 소개한 절]에서는 나누는 수가 0이 아니면 종료하지만 Lean이 받아들이지 않는 나눗셈 함수를 살펴보았다. 나눗셈이 종료한다는 것을 증명하려면 부등식에 관한 성질 하나가 필요하다.

Lean은 다음 나눗셈 정의가 종료한다는 것을 증명하지 못한다.
```anchor divTermination (module := Examples.ProgramsProofs.Div)
def div (n k : Nat) : Nat :=
  if n < k then
    0
  else
    1 + div (n - k) k
```

```anchorError divTermination (module := Examples.ProgramsProofs.Div)
fail to show termination for
  div
with errors
failed to infer structural recursion:
Not considering parameter k of div:
  it is unchanged in the recursive calls
Cannot use parameter n:
  failed to eliminate recursive application
    div (n - k) k


failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
k n : Nat
h✝ : ¬n < k
⊢ n - k < n
```

실제로 항상 종료하는 함수가 아니니 당연한 결과다! {anchorName divTermination (module:=Examples.ProgramsProofs.Div)}`k`가 {anchorTerm divTermination (module:=Examples.ProgramsProofs.Div)}`0`이면 {anchorName divTermination (module:=Examples.ProgramsProofs.Div)}`n`의 값이 줄어들지 않아 무한히 반복한다.

:::paragraph
{anchorName divRecursiveWithProof (module:=Examples.ProgramsProofs.Div)}`k`가 {anchorTerm divRecursiveNeedsProof (module:=Examples.ProgramsProofs.Div)}`0`이 아니라는 증거를 받도록 함수를 다시 작성하면 Lean이 종료성을 자동으로 증명할 수 있다.

```anchor divRecursiveNeedsProof (module := Examples.ProgramsProofs.Div)
def div (n k : Nat) (ok : k ≠ 0) : Nat :=
  if h : n < k then
    0
  else
    1 + div (n - k) k ok
```
:::

이렇게 정의한 {anchorName divRecursiveWithProof (module:=Examples.ProgramsProofs.Div)}`div`가 종료하는 이유는 재귀 호출마다 첫 번째 인수 {anchorName divRecursiveWithProof (module:=Examples.ProgramsProofs.Div)}`n`이 작아지기 때문이다. 이를 {kw}`termination_by` 절로 표현할 수 있다.


```anchor divRecursiveWithProof (module := Examples.ProgramsProofs.Div)
def div (n k : Nat) (ok : k ≠ 0) : Nat :=
  if h : n < k then
    0
  else
    1 + div (n - k) k ok
termination_by n
```


# 연습문제
%%%
tag := "inequalities-exercises"
%%%

{tactic}`grind`를 사용하지 않고 다음 정리들을 증명하라.

 * 모든 자연수 $`n`에 대해 $`0 < n + 1`이다.
 * 모든 자연수 $`n`에 대해 $`0 \leq n`이다.
 * 모든 자연수 $`n`과 $`k`에 대해 $`(n + 1) - (k + 1) = n - k`이다.
 * 모든 자연수 $`n`과 $`k`에 대해 $`k < n`이면 $`n \neq 0`이다.
 * 모든 자연수 $`n`에 대해 $`n - n = 0`이다.
 * 모든 자연수 $`n`과 $`k`에 대해 $`n + 1 < k`이면 $`n < k`이다.
