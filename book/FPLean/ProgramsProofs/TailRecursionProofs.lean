module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.TCO"

#doc (Manual) "동등성 증명" =>
%%%
tag := "proving-tail-rec-equiv"
file := "Proving-Equivalence"
%%%

누산기를 사용하는 꼬리 재귀 함수로 프로그램을 다시 작성하면 코드가 원래 모습과 사뭇 달라질 수 있다. 원래의 재귀 함수는 대개 훨씬 이해하기 쉽지만 실행 중에 스택 공간이 바닥날 위험이 있다. 먼저 두 프로그램을 예제에 적용해 간단한 버그를 걸러 낸 뒤, 두 프로그램이 동등하다는 사실을 증명으로 확실히 보일 수 있다.

# 두 {lit}`sum` 함수가 같다는 증명
%%%
tag := "proving-sum-equal"
%%%

두 {lit}`sum` 함수가 같다는 것을 증명해 보자. 먼저 정리의 명제를 적고 증명을 위한 자리를 마련한다.
```anchor sumEq0
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  skip
```
예상대로 Lean은 해결하지 못한 목표를 보여 준다.
```anchorError sumEq0
unsolved goals
⊢ NonTail.sum = Tail.sum
```

{anchorName sumEq0}`NonTail.sum`과 {anchorName sumEq0}`Tail.sum`는 정의상 같지 않으므로 여기서 {kw}`rfl` 택틱을 적용할 수 없다. 두 함수가 정의상 같아야만 등식을 증명할 수 있는 것은 아니다. 같은 입력에서 두 함수의 출력이 같음을 보여도 두 함수가 같다는 것을 증명할 수 있다. 즉 가능한 모든 입력 $`x`에 대해 $`f(x) = g(x)`임을 보이면 $`f = g`를 증명할 수 있다. 이 원리를 _함수 외연성_(function extensionality)이라고 한다. 바로 이 원리로 {anchorName sumEq0}`NonTail.sum`과 {anchorName sumEq0}`Tail.sum`이 같다고 할 수 있다. 둘 다 수의 리스트를 받아 그 합을 구하기 때문이다.

Lean의 택틱 언어에서는 {anchorTerm sumEq1}`funext` 뒤에 임의의 인수를 가리킬 이름을 적어 함수 외연성을 적용한다. 그러면 그 인수가 문맥에 가정으로 추가되고, 목표는 두 함수를 이 인수에 적용한 결과가 같음을 증명하는 것으로 바뀐다.
```anchor sumEq1
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
```
```anchorError sumEq1
unsolved goals
xs : List Nat
⊢ NonTail.sum xs = Tail.sum xs
```

이 목표는 인수 {anchorName sumEq1}`xs`에 대한 귀납법으로 증명할 수 있다. 두 {lit}`sum` 함수는 모두 빈 리스트에서 {anchorTerm TailSum}`0`을 반환한다. 이것이 기초 단계다. 입력 리스트의 맨 앞에 수 하나를 추가하면 두 함수 모두 그 수를 결과에 더한다. 이것이 귀납 단계다. {anchorTerm sumEq2a}`induction` 택틱을 실행하면 두 목표가 생긴다.
```anchor sumEq2a
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  induction xs with
  | nil => skip
  | cons y ys ih => skip
```
```anchorError sumEq2a
unsolved goals
case nil
⊢ NonTail.sum [] = Tail.sum []
```
```anchorError sumEq2b
unsolved goals
case cons
y : Nat
ys : List Nat
ih : NonTail.sum ys = Tail.sum ys
⊢ NonTail.sum (y :: ys) = Tail.sum (y :: ys)
```

{anchorName sumEq3}`nil`에 해당하는 기초 단계는 {anchorTerm sumEq3}`rfl`로 해결할 수 있다. 두 함수 모두 빈 리스트를 받으면 {anchorTerm TailSum}`0`을 반환하기 때문이다.
```anchor sumEq3
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  induction xs with
  | nil => rfl
  | cons y ys ih => skip
```

귀납 단계에서는 먼저 {anchorTerm sumEq4}`simp`에 {anchorName sumEq4}`NonTail.sum`과 {anchorName sumEq4}`Tail.sum`의 정의를 펼치도록 지정해 목표를 단순화한다.
```anchor sumEq4
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp [NonTail.sum, Tail.sum]
```
```anchorError sumEq4
unsolved goals
case cons
y : Nat
ys : List Nat
ih : NonTail.sum ys = Tail.sum ys
⊢ y + NonTail.sum ys = Tail.sumHelper 0 (y :: ys)
```
{anchorName sumEq5}`Tail.sum`의 정의를 펼쳐 보니 곧바로 {anchorName sumEq5}`Tail.sumHelper`를 호출한다. 이 함수의 정의도 펼쳐 단순화하자.
```anchor sumEq5
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp [NonTail.sum, Tail.sum, Tail.sumHelper]
```
그 결과로 나온 목표에서는 {anchorName TailSum}`sumHelper`가 계산을 한 단계 진행해 누산기에 {anchorName sumEq5}`y`를 더했다.
```anchorError sumEq5
unsolved goals
case cons
y : Nat
ys : List Nat
ih : NonTail.sum ys = Tail.sum ys
⊢ y + NonTail.sum ys = Tail.sumHelper y ys
```
귀납 가정으로 치환하면 목표에서 {anchorName sumEq6}`NonTail.sum`이 모두 사라진다.
```anchor sumEq6
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp [NonTail.sum, Tail.sum, Tail.sumHelper]
    rw [ih]
```
```anchorError sumEq6
unsolved goals
case cons
y : Nat
ys : List Nat
ih : NonTail.sum ys = Tail.sum ys
⊢ y + Tail.sum ys = Tail.sumHelper y ys
```
새 목표는 리스트의 합에 어떤 수를 더한 값이 그 수를 {anchorName TailSum}`sumHelper`의 초기 누산기로 사용한 결과와 같다는 명제다. 더 명확하게 살펴보기 위해 이 목표를 별도의 정리로 증명하자.
```anchor sumEqHelperBad0
theorem helper_add_sum_accum (xs : List Nat) (n : Nat) :
    n + Tail.sum xs = Tail.sumHelper n xs := by
  skip
```
```anchorError sumEqHelperBad0
unsolved goals
xs : List Nat
n : Nat
⊢ n + Tail.sum xs = Tail.sumHelper n xs
```
이번에도 귀납법으로 증명하고 기초 단계는 {anchorTerm sumEqHelperBad1}`rfl`로 해결한다.
```anchor sumEqHelperBad1
theorem helper_add_sum_accum (xs : List Nat) (n : Nat) :
    n + Tail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil => rfl
  | cons y ys ih => skip
```
```anchorError sumEqHelperBad1
unsolved goals
case cons
n y : Nat
ys : List Nat
ih : n + Tail.sum ys = Tail.sumHelper n ys
⊢ n + Tail.sum (y :: ys) = Tail.sumHelper n (y :: ys)
```
귀납 단계이므로 목표를 귀납 가정 {anchorName sumEqHelperBad2}`ih`와 일치할 때까지 단순화해 보자. {anchorName sumEqHelperBad2}`Tail.sum`과 {anchorName sumEqHelperBad2}`Tail.sumHelper`의 정의로 단순화하면 다음과 같다.
```anchor sumEqHelperBad2
theorem helper_add_sum_accum (xs : List Nat) (n : Nat) :
    n + Tail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp [Tail.sum, Tail.sumHelper]
```
```anchorError sumEqHelperBad2
unsolved goals
case cons
n y : Nat
ys : List Nat
ih : n + Tail.sum ys = Tail.sumHelper n ys
⊢ n + Tail.sumHelper y ys = Tail.sumHelper (y + n) ys
```
여기서는 귀납 가정으로 {lit}`Tail.sumHelper (y + n) ys`를 치환하고 싶지만 식이 일치하지 않는다. 귀납 가정은 {lit}`Tail.sumHelper n ys`에 쓸 수 있는데, 목표에 나타나는 식은 {lit}`Tail.sumHelper (y + n) ys`다.

# 두 번째 시도
%%%
tag := "proving-sum-equal-again"
%%%

무작정 증명을 이어 가기 전에 한 걸음 물러서서 생각해 보자. 꼬리 재귀를 사용하는 함수와 사용하지 않는 함수가 같은 이유는 무엇일까? 리스트의 각 원소를 처리할 때 누산기가 늘어나는 양은 원래 함수가 재귀 호출의 결과에 더하는 양과 같다. 이 점에 착안하면 증명이 간결해진다. 중요한 것은 누산기의 값이 _무엇이든_ 귀납 가정을 적용할 수 있게 귀납 증명을 구성하는 것이다.

앞의 시도는 접어 두고, 방금 관찰한 관계를 명제로 표현해 보자.
```anchor nonTailEqHelper0
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  skip
```
여기서 중요한 점은 {anchorName nonTailEqHelper0}`n`을 콜론 뒤의 타입에 넣었다는 것이다. 그러면 목표가 ‘모든 {lit}`n`에 대해’라는 뜻의 {lit}`∀ (n : Nat)`로 시작한다.
```anchorError nonTailEqHelper0
unsolved goals
xs : List Nat
⊢ ∀ (n : Nat), n + NonTail.sum xs = Tail.sumHelper n xs
```
이 상태에서 귀납법 택틱을 적용하면 각 목표에도 ‘모든’이라는 조건이 들어간다.
```anchor nonTailEqHelper1a
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil => skip
  | cons y ys ih => skip
```
{anchorName nonTailEqHelper1a}`nil`의 목표는 다음과 같다.
```anchorError nonTailEqHelper1a
unsolved goals
case nil
⊢ ∀ (n : Nat), n + NonTail.sum [] = Tail.sumHelper n []
```
{anchorName nonTailEqHelper1a}`cons`의 귀납 단계에서는 귀납 가정과 증명할 목표 양쪽에 ‘모든 {lit}`n`에 대해’가 들어 있다.
```anchorError nonTailEqHelper1b
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
⊢ ∀ (n : Nat), n + NonTail.sum (y :: ys) = Tail.sumHelper n (y :: ys)
```
증명해야 할 명제가 강해진 만큼 귀납 가정도 더 널리 쓸 수 있게 되었다.

‘모든 $`x`에 대해’로 시작하는 명제를 수학적으로 증명하려면 먼저 임의의 $`x`를 하나 택하고 명제를 증명한다. 여기서 ‘임의’라는 말은 $`x`에 관해 어떤 성질도 더 가정하지 않는다는 뜻이다. 그러므로 증명한 명제는 _어느_ $`x`에나 성립한다. Lean에서 ‘모든’으로 시작하는 명제는 의존 함수 타입이다. 그 타입을 갖는 함수에 어떤 값을 적용하든 해당 명제의 증거가 나온다. 이때 임의의 $`x`를 고르는 일은 {lit}`fun x => ...`로 함수를 작성하는 것에 해당한다. 택틱 언어에서 임의의 $`x`를 도입할 때는 {kw}`intro`를 쓴다. 택틱 스크립트가 끝나면 내부적으로 함수가 만들어진다. {kw}`intro`에는 이 임의의 값을 부를 이름을 적는다.

{anchorName nonTailEqHelper2}`nil`의 경우에 {kw}`intro` 택틱을 쓰면 목표에서 {lit}`∀ (n : Nat),`가 사라지고 가정 {lit}`n : Nat`이 추가된다.
```anchor nonTailEqHelper2
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil => intro n
  | cons y ys ih => skip
```
```anchorError nonTailEqHelper2
unsolved goals
case nil
n : Nat
⊢ n + NonTail.sum [] = Tail.sumHelper n []
```
이 명제적 등식의 양변은 모두 정의상 {anchorName nonTailEqHelper3}`n`과 같으므로 {anchorTerm nonTailEqHelper3}`rfl`로 충분하다.
```anchor nonTailEqHelper3
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih => skip
```
{anchorName nonTailEqHelper3}`cons`의 목표에도 ‘모든’이 들어 있다.
```anchorError nonTailEqHelper3
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
⊢ ∀ (n : Nat), n + NonTail.sum (y :: ys) = Tail.sumHelper n (y :: ys)
```
따라서 여기서도 {kw}`intro`를 쓸 수 있다.
```anchor nonTailEqHelper4
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih =>
    intro n
```
```anchorError nonTailEqHelper4
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
n : Nat
⊢ n + NonTail.sum (y :: ys) = Tail.sumHelper n (y :: ys)
```
이제 목표에는 {anchorName nonTailEqHelper5}`NonTail.sum`과 {anchorName nonTailEqHelper5}`Tail.sumHelper`를 각각 {lit}`y :: ys`에 적용한 식이 있다. 다음 단계가 잘 드러나도록 단순화하자.
```anchor nonTailEqHelper5
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih =>
    intro n
    simp [NonTail.sum, Tail.sumHelper]
```
```anchorError nonTailEqHelper5
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
n : Nat
⊢ n + (y + NonTail.sum ys) = Tail.sumHelper (y + n) ys
```
이 목표는 귀납 가정과 거의 일치한다. 두 군데만 고치면 된다.
 * 등식의 좌변은 {lit}`n + (y + NonTail.sum ys)`인데, 귀납 가정을 쓰려면 어떤 수에 {lit}`NonTail.sum ys`를 더한 꼴이어야 한다. 즉 좌변을 {lit}`(n + y) + NonTail.sum ys`로 바꾸어야 한다. 자연수 덧셈의 결합 법칙에 따라 이렇게 바꿀 수 있다.
 * 원문에서는 좌변을 {lit}`(y + n) + NonTail.sum ys`로 바꾼 뒤 양변이 귀납 가정과 일치하려면 우변의 누산기 인수를 {lit}`y + n`에서 {lit}`n + y`로 바꾸어야 한다고 설명한다. 이 치환에는 덧셈의 교환 법칙을 쓴다.

역자주: 바로 앞 항목과 아래의 실제 증명에서 결합 법칙을 적용한 뒤 좌변의 첫 두 항은 누산기 값, 리스트의 머리 순서다. 따라서 우변의 누산기도 그 순서로 바꾼다.

Lean 표준 라이브러리에는 덧셈의 결합 법칙과 교환 법칙이 이미 증명되어 있다. 결합 법칙의 증명 {anchorTerm NatAddAssoc}`Nat.add_assoc`의 타입은 {anchorTerm NatAddAssoc}`(n m k : Nat) → (n + m) + k = n + (m + k)`이고, 교환 법칙의 증명 {anchorTerm NatAddComm}`Nat.add_comm`의 타입은 {anchorTerm NatAddComm}`(n m : Nat) → n + m = m + n`이다. 보통 {kw}`rw` 택틱에는 타입이 등식인 식을 전달한다. 하지만 반환 타입이 등식인 의존 함수를 전달하면 목표의 일부와 그 등식이 일치하도록 함수의 인수를 찾아 준다. 여기서 결합 법칙을 적용할 곳은 한 군데뿐이다. 다만 목표와 일치하는 것은 {anchorTerm NatAddAssoc}`(n + m) + k = n + (m + k)`의 우변이므로 치환 방향을 뒤집어야 한다.
```anchor nonTailEqHelper6
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih =>
    intro n
    simp [NonTail.sum, Tail.sumHelper]
    rw [←Nat.add_assoc]
```
```anchorError nonTailEqHelper6
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
n : Nat
⊢ n + y + NonTail.sum ys = Tail.sumHelper (y + n) ys
```
하지만 곧바로 {anchorTerm nonTailEqHelper7}`rw [Nat.add_comm]`을 쓰면 원하는 결과를 얻지 못한다. {kw}`rw`가 다른 위치를 선택해서 다음과 같은 목표가 생긴다.
```anchor nonTailEqHelper7
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih =>
    intro n
    simp [NonTail.sum, Tail.sumHelper]
    rw [←Nat.add_assoc]
    rw [Nat.add_comm]
```
```anchorError nonTailEqHelper7
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
n : Nat
⊢ NonTail.sum ys + (n + y) = Tail.sumHelper (y + n) ys
```
{anchorName nonTailEqHelper8}`Nat.add_comm`의 인수로 {anchorName nonTailEqHelper8}`y`와 {anchorName nonTailEqHelper8}`n`을 직접 지정하면 해결된다.
```anchor nonTailEqHelper8
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil =>
    intro n
    rfl
  | cons y ys ih =>
    intro n
    simp [NonTail.sum, Tail.sumHelper]
    rw [←Nat.add_assoc]
    rw [Nat.add_comm y n]
```
```anchorError nonTailEqHelper8
unsolved goals
case cons
y : Nat
ys : List Nat
ih : ∀ (n : Nat), n + NonTail.sum ys = Tail.sumHelper n ys
n : Nat
⊢ n + y + NonTail.sum ys = Tail.sumHelper (n + y) ys
```
이제 목표가 귀납 가정과 일치한다. 정확히 말하면 귀납 가정의 타입은 의존 함수 타입이고, {anchorName nonTailEqHelperDone}`ih`에 {anchorTerm nonTailEqHelperDone}`n + y`를 적용한 결과가 바로 원하는 타입이다. {kw}`exact` 택틱은 인수의 타입이 목표와 정확히 일치하면 증명을 마무리한다.

```anchor nonTailEqHelperDone
theorem non_tail_sum_eq_helper_accum (xs : List Nat) :
    (n : Nat) → n + NonTail.sum xs = Tail.sumHelper n xs := by
  induction xs with
  | nil => intro n; rfl
  | cons y ys ih =>
    intro n
    simp [NonTail.sum, Tail.sumHelper]
    rw [←Nat.add_assoc]
    rw [Nat.add_comm y n]
    exact ih (n + y)
```

원래 증명으로 돌아가 보자. 목표를 보조 정리의 타입에 맞추는 일만 조금 더 하면 된다. 첫 단계는 이번에도 함수 외연성을 적용하는 것이다.
```anchor nonTailEqReal0
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
```
```anchorError nonTailEqReal0
unsolved goals
xs : List Nat
⊢ NonTail.sum xs = Tail.sum xs
```
이어서 {anchorName nonTailEqReal1}`Tail.sum`의 정의를 펼치면 {anchorName TailSum}`Tail.sumHelper`가 드러난다.
```anchor nonTailEqReal1
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  simp [Tail.sum]
```
```anchorError nonTailEqReal1
unsolved goals
xs : List Nat
⊢ NonTail.sum xs = Tail.sumHelper 0 xs
```
이제 타입이 거의 일치하지만 보조 정리의 좌변에는 덧셈 항이 하나 더 있다. 목표는 {lit}`NonTail.sum xs = Tail.sumHelper 0 xs`인 반면, {anchorName nonTailEqHelper0}`non_tail_sum_eq_helper_accum`에 {anchorName nonTailEqReal2}`xs`와 {anchorTerm NatZeroAdd}`0`을 적용하면 {lit}`0 + NonTail.sum xs = Tail.sumHelper 0 xs`라는 타입이 나온다. 표준 라이브러리에 있는 또 하나의 증명 {anchorTerm NatZeroAdd}`Nat.zero_add`의 타입은 {anchorTerm NatZeroAdd}`(n : Nat) → 0 + n = n`이다. 이 함수를 {anchorTerm nonTailEqReal2}`NonTail.sum xs`에 적용하면 타입이 {anchorTerm NatZeroAddApplied}`0 + NonTail.sum xs = NonTail.sum xs`인 식을 얻는다. 따라서 오른쪽에서 왼쪽으로 치환하면 원하는 목표가 된다.
```anchor nonTailEqReal2
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  simp [Tail.sum]
  rw [←Nat.zero_add (NonTail.sum xs)]
```
```anchorError nonTailEqReal2
unsolved goals
xs : List Nat
⊢ 0 + NonTail.sum xs = Tail.sumHelper 0 xs
```
마지막으로 보조 정리를 적용해 증명을 마무리한다.

```anchor nonTailEqRealDone
theorem non_tail_sum_eq_tail_sum : NonTail.sum = Tail.sum := by
  funext xs
  simp [Tail.sum]
  rw [←Nat.zero_add (NonTail.sum xs)]
  exact non_tail_sum_eq_helper_accum xs 0
```

이 증명은 누산기를 전달하는 꼬리 재귀 함수가 원래의 재귀 함수와 같다는 사실을 증명하는 일반적인 방법을 보여 준다. 먼저 누산기의 초깃값과 최종 결과의 관계를 찾는다. 예를 들어 {anchorName TailSum}`Tail.sumHelper`의 누산기를 {anchorName accum_stmt}`n`으로 시작하면 리스트의 합을 {anchorName accum_stmt}`n`에 더한 값이 나온다. {anchorName accum_stmt}`Tail.reverseHelper`의 누산기를 {anchorName accum_stmt}`ys`로 시작하면 입력 리스트를 뒤집어 {anchorName accum_stmt}`ys` 앞에 붙인 리스트가 나온다. 다음으로 이 관계를 정리로 서술하고 귀납법으로 증명한다. 실제로 누산기는 {anchorTerm TailSum}`0`이나 {anchorTerm accum_stmt}`[]`처럼 연산 결과에 영향을 주지 않는 값으로 초기화하지만, 충분히 강한 귀납 가정을 얻으려면 임의의 초깃값을 허용하는 일반화된 명제가 필요하다. 마지막으로 이 보조 정리에 실제 누산기의 초깃값을 대입해 원하는 증명을 얻는다. 예를 들어 {anchorName nonTailEqRealDone}`non_tail_sum_eq_tail_sum`에서는 누산기의 값으로 {anchorTerm TailSum}`0`을 지정한다. 이때 초깃값이 알맞은 자리에 나타나도록 목표를 치환해야 할 수도 있다.

# 함수적 귀납법
%%%
tag := "fun-induction"
%%%

{anchorName nonTailEqRealDone}`non_tail_sum_eq_helper_accum`의 증명은 {anchorName TailSum}`Tail.sumHelper`의 구현을 충실히 따라간다. 하지만 구현과 수학적 귀납법이 요구하는 구조가 정확히 들어맞지는 않아 가정 {anchorName nonTailEqHelperDone}`n`을 주의해서 다루어야 했다. {anchorName nonTailEqHelperDone}`non_tail_sum_eq_helper_accum`에서는 그리 번거롭지 않았지만, 함수 정의가 {tactic}`induction`에서 기대하는 구조와 크게 다르면 챙겨야 할 세부 사항도 늘어난다.

Lean에서는 재귀 함수의 인수 하나에 대해 귀납법을 적용할 수도 있고, 함수가 실제로 재귀 호출을 수행하는 구조를 따라 귀납법을 적용할 수도 있다. 후자를 {termAnchor "--tech-term-functional-induction"}[]{deftech (key := "functional induction")}[_함수적 귀납법_](functional induction)이라고 한다. 함수의 실행 경로 가운데 재귀 호출이 없는 분기마다 기초 단계가 하나씩 생기고, 재귀 호출이 있는 분기마다 귀납 단계가 생긴다. 재귀 호출이 없는 분기에서는 정리가 성립함을 보인다. 재귀 분기에서는 각각의 재귀 호출 결과에 대해 정리가 성립한다고 가정하고 그 분기 전체의 결과에 대해서도 성립함을 보인다.

:::paragraph
함수적 귀납법을 쓰면 {anchorName nonTailEqHelperFunInd1}`non_tail_sum_eq_helper_accum`의 증명이 간단해진다.
```anchor nonTailEqHelperFunInd1
theorem non_tail_sum_eq_helper_accum (xs : List Nat) (n : Nat) :
    n + NonTail.sum xs = Tail.sumHelper n xs := by
  fun_induction Tail.sumHelper with
  | case1 n => skip
  | case2 n y ys ih => skip
```
증명의 각 분기는 {anchorName TailSum}`Tail.sumHelper`의 해당 분기와 일치한다.
```anchorTerm TailSum
def Tail.sumHelper (soFar : Nat) : List Nat → Nat
  | [] => soFar
  | x :: xs => sumHelper (x + soFar) xs
```
첫 번째 분기 {anchorTerm nonTailEqHelperFunInd1}`case1`에서 등식의 우변은 누산기의 값이다. 증명에서는 이 값을 {anchorName nonTailEqHelperFunInd1}`n`이라고 부른다.
```anchorError nonTailEqHelperFunInd1
unsolved goals
case case1
n : Nat
⊢ n + NonTail.sum [] = n
```
두 번째 분기 {anchorTerm nonTailEqHelperFunInd1}`case2`에서 등식의 우변은 꼬리 재귀 반복의 다음 단계다.
```anchorError nonTailEqHelperFunInd1
unsolved goals
case case2
n y : Nat
ys : List Nat
ih : y + n + NonTail.sum ys = Tail.sumHelper (y + n) ys
⊢ n + NonTail.sum (y :: ys) = Tail.sumHelper (y + n) ys
```
:::

:::paragraph
이제 증명을 더 간단하게 쓸 수 있다. 어떤 덧셈의 성질을 쓰는지를 비롯해 논증의 핵심은 같지만, 누산기의 값을 일일이 맞춰 줄 필요가 없어졌다. 귀납 가정에도 따로 인수를 대입할 필요 없이 그대로 적용하면 된다.
```anchor nonTailEqHelperFunInd2
theorem non_tail_sum_eq_helper_accum (xs : List Nat) (n : Nat) :
    n + NonTail.sum xs = Tail.sumHelper n xs := by
  fun_induction Tail.sumHelper with
  | case1 n => simp [NonTail.sum]
  | case2 n y ys ih =>
    simp [NonTail.sum]
    rw [←Nat.add_assoc]
    rw [Nat.add_comm n y]
    assumption
```
:::

:::paragraph
{tactic}`grind` 택틱은 이런 목표를 해결하기에 알맞다. {tactic}`simp`나 {tactic}`rw`와 달리 정해진 방향으로 치환하지 않는다. 내부에서 사실들을 모아 가며 목표를 완전히 증명하거나 더 진행할 수 없을 때까지 추론한다. 덧셈의 결합 법칙과 교환 법칙 같은 기본적인 산술 성질을 사용하도록 미리 설정되어 있고, 귀납 가정 같은 지역 가정도 자동으로 사용한다. {tactic}`grind`를 쓰면 증명이 짧아지고 요점도 선명해진다.
```anchor nonTailEqHelperFunInd3
theorem non_tail_sum_eq_helper_accum (xs : List Nat) (n : Nat) :
    n + NonTail.sum xs = Tail.sumHelper n xs := by
  fun_induction Tail.sumHelper <;> grind [NonTail.sum]
```
숙련된 프로그래머에게 이 증명을 설명할 때도 같은 말을 할 수 있다. “{anchorName nonTailEqHelperFunInd3}`Tail.sumHelper`의 두 분기만 확인하면 된다!”
:::

# 연습문제
%%%
tag := "tail-recursion-proof-exercises"
%%%

## 준비 운동
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Proving-Equivalence--Exercise--Warming-Up"
%%%

{kw}`induction` 택틱을 사용해 {anchorName NatZeroAdd}`Nat.zero_add`, {anchorName NatAddAssoc}`Nat.add_assoc`, {anchorName NatAddComm}`Nat.add_comm`의 증명을 직접 작성하라.

## 누산기를 사용하는 함수의 증명
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Proving-Equivalence--Exercise--More-Accumulator-Proofs"
%%%

### 리스트 뒤집기
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Proving-Equivalence--Exercise--More-Accumulator-Proofs--Reversing-Lists"
%%%

{anchorName NonTailSum}`sum`의 증명을 응용해 {anchorName NonTailReverse}`NonTail.reverse`와 {anchorName TailReverse}`Tail.reverse`가 같음을 증명하라. 먼저 {anchorName TailReverse}`Tail.reverseHelper`에 전달하는 누산기의 값과 꼬리 재귀를 사용하지 않고 리스트를 뒤집은 결과 사이의 관계를 생각해 보자. {anchorName TailSum}`Tail.sumHelper`의 누산기에 어떤 수를 더하는 것은 최종 합에 그 수를 더하는 것과 같다. 마찬가지로 {anchorName TailReverse}`Tail.reverseHelper`의 누산기에 {anchorName names}`List.cons`로 원소를 추가하면 최종 결과에는 어떤 변화가 생길까? 누산기의 초깃값을 서너 가지 정해 종이에 직접 계산하면서 관계를 찾아보라. 그 관계를 바탕으로 적절한 보조 정리를 증명하라. 리스트에 대한 귀납법과 함수적 귀납법으로 이 보조 정리를 각각 증명해 보라. 그런 다음 원래 증명하려던 정리를 서술하라. {anchorName reverseEqStart}`NonTail.reverse`와 {anchorName TailReverse}`Tail.reverse`은 다형 함수이므로 두 함수가 같다고 서술하려면 {lit}`@`를 붙여 Lean이 {anchorName reverseEqStart}`α`에 사용할 타입을 추론하지 않도록 해야 한다. 이렇게 {anchorName reverseEqStart}`α`를 일반 인수로 다루면 {kw}`funext`에 {anchorName reverseEqStart}`α`와 {anchorName reverseEqStart}`xs`를 모두 지정해야 한다.
```anchor reverseEqStart
theorem non_tail_reverse_eq_tail_reverse :
    @NonTail.reverse = @Tail.reverse := by
  funext α xs
```
그러면 다음과 같이 증명하기에 알맞은 목표를 얻는다.
```anchorError reverseEqStart
unsolved goals
α : Type u_1
xs : List α
⊢ NonTail.reverse xs = Tail.reverse xs
```


### 팩토리얼
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Proving-Equivalence--Exercise--More-Accumulator-Proofs--Factorial"
%%%


앞 절의 연습문제에 나온 {anchorName NonTailFact}`NonTail.factorial`이 자신이 작성한 꼬리 재귀 함수와 같음을 증명하라. 누산기와 결과 사이의 관계를 찾아 적절한 보조 정리를 증명하라.
