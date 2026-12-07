module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Induction"

#doc (Manual) "막간: 택틱, 귀납법, 증명" =>
%%%
tag := "tactics-induction-proofs"
file := "Interlude___-Tactics___-Induction___-and-Proofs"
number := false
htmlSplit := .never
%%%

# 증명을 작성할 때 Lean이 보여 주는 정보
%%%
tag := "proofs-and-uis"
%%%

이 책에서는 증명을 한 번에 작성해 Lean에 제출하면 Lean이 오류 메시지로 무엇을 더 증명해야 하는지 알려 주는 것처럼 설명한다. 실제로 Lean에서 증명을 작성하는 과정은 이보다 훨씬 편하다. 커서를 옮길 때마다 그 위치의 증명 상태가 나타나고, 증명을 돕는 대화형 기능도 여러 가지다. 자세한 사용법은 사용 중인 Lean 개발 환경의 문서를 참고하자.

이 책에서는 증명을 조금씩 작성하며 단계마다 어떤 메시지가 나타나는지 살펴본다. 숙련자가 증명을 작성하는 과정보다 훨씬 느리지만, Lean이 증명 도중 어떤 정보를 제공하는지 알 수 있다. 미완성인 증명이 차츰 완성되는 모습을 지켜보는 것 자체도 증명을 이해하는 데 도움이 된다. 증명 작성에 익숙해지면 Lean의 메시지를 볼 때 오류가 났다는 생각보다는 다음 단계를 생각할 실마리를 얻었다는 느낌이 들 것이다. 이처럼 Lean과 대화하며 증명하는 방법을 익히는 것이 중요하다.

# 재귀와 귀납법
%%%
tag := "recursion-vs-induction"
%%%

앞 장의 함수 {anchorName plusR_succ_left (module := Examples.DependentTypes.Pitfalls)}`plusR_succ_left`와 {anchorName plusR_zero_left_thm (module:=Examples.DependentTypes.Pitfalls)}`plusR_zero_left`은 두 가지 관점에서 볼 수 있다. 하나는 명제의 증거를 구성하는 재귀 함수로 보는 것이다. 다른 재귀 함수가 리스트나 문자열 같은 자료구조를 구성하는 것과 같다. 또 하나는 _수학적 귀납법_에 따른 증명으로 보는 것이다.

수학적 귀납법으로 어떤 명제가 _모든_ 자연수에 대해 성립함을 증명하려면 다음 두 단계를 거친다.
 1. $`0`에 대해 명제가 성립함을 보인다. 이를 _기초 단계_라고 한다.
 2. 임의의 자연수 $`n`에 대해 명제가 성립한다고 가정하고, $`n + 1`에 대해서도 성립함을 보인다. 이를 _귀납 단계_라고 한다. $`n`에 대해 명제가 성립한다는 가정을 _귀납 가정_이라고 한다.

자연수를 _하나하나_ 모두 확인할 수는 없다. 귀납법으로 증명하면 어느 자연수를 택하든 원칙적으로 그 수에 대한 증명을 펼쳐 쓸 수 있다. 예를 들어 3에 대한 구체적인 증명이 필요하다면 기초 단계에서 시작해 귀납 단계를 세 번 적용하면 된다. 그러면 0, 1, 2를 거쳐 마지막으로 3에 대해 명제가 성립함을 보일 수 있다. 어느 자연수에나 이 방법을 쓸 수 있으므로 모든 자연수에 대한 증명이 된다.

# 귀납법 택틱
%%%
tag := "induction-tactic"
%%%

{anchorName plusR_zero_left_done (module:=Examples.DependentTypes.Pitfalls)}`congrArg` 같은 보조 함수를 이용해 귀납 증명을 재귀 함수로 작성하면 증명의 의도가 잘 드러나지 않을 때가 있다. 재귀 함수에 귀납법의 구조가 담겨 있는 것은 사실이지만, 재귀 함수는 증명을 _표현하는 한 방식_으로 보는 편이 좋다. 게다가 Lean의 택틱을 사용하면 재귀 함수를 직접 작성할 때와 달리 증명 구성의 여러 단계를 자동화할 수 있다. Lean에는 택틱 블록 하나에서 귀납 증명 전체를 작성할 수 있는 귀납법 _택틱_이 있다. 귀납법에 대응하는 재귀 함수는 Lean이 내부에서 구성한다.

{kw}`induction` 택틱으로 {anchorName plusR_zero_left_done (module:=Examples.DependentTypes.Pitfalls)}`plusR_zero_left`를 증명해 보자. 먼저 시그니처를 작성한다. 이번에는 실제로 정리를 증명하므로 {kw}`theorem`을 쓴다. 정의의 본문에는 {anchorTerm plusR_ind_zero_left_1}`by induction k`를 넣는다.
```anchor plusR_ind_zero_left_1
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k
```
그러면 다음과 같이 목표가 두 개 나타난다.
```anchorError plusR_ind_zero_left_1
unsolved goals
case zero
⊢ 0 = Nat.plusR 0 0

case succ
n✝ : Nat
a✝ : n✝ = Nat.plusR 0 n✝
⊢ n✝ + 1 = Nat.plusR 0 (n✝ + 1)
```
택틱 블록은 Lean 타입 검사기가 파일을 처리할 때 실행하는 프로그램이다. C 전처리기 매크로와 비슷하지만 훨씬 강력하다. 실제 프로그램은 택틱이 생성한다.

택틱 언어에서는 목표가 여러 개일 수 있다. 각 목표에는 타입 하나와 그 목표에서 쓸 수 있는 가정들이 있다. 밑줄을 자리표시자로 쓸 때와 비슷하다. 타입은 증명할 내용을 나타내고, 가정은 현재 범위에서 사용할 수 있는 것을 나타낸다. {lit}`case zero`에는 가정이 없고 타입은 {anchorTerm others}`Nat.zero = Nat.plusR 0 Nat.zero`이다. 정리의 명제에서 {anchorName plusR_ind_zero_left_1}`k`를 {anchorTerm others}`0`으로 바꾼 것이다. {lit}`case succ`에는 {lit}`n✝`과 {lit}`n_ih✝`이라는 두 가정이 있다. 내부적으로 {anchorTerm plusR_ind_zero_left_1}`induction` 택틱은 의존 패턴 매칭을 만들어 전체 타입을 각 경우에 맞게 구체화한다. 여기서 {lit}`n✝`은 패턴에서 {anchorName others}`Nat.succ`에 전달한 인수다. 가정 {lit}`n_ih✝`은 이렇게 생성한 함수를 {lit}`n✝`에 재귀 호출한 결과를 나타낸다. 그 타입은 정리 전체의 타입에서 {anchorName plusR_ind_zero_left_1}`k`를 {lit}`n✝`으로 바꾼 것이다. {lit}`case succ`에서 증명할 타입은 정리의 명제에서 {anchorName plusR_ind_zero_left_1}`k`를 {lit}`Nat.succ n✝`으로 바꾼 것이다.

{anchorTerm plusR_ind_zero_left_1}`induction` 택틱이 만든 두 목표는 수학적 귀납법의 기초 단계와 귀납 단계에 대응한다. 기초 단계는 {lit}`case zero`이다. {lit}`case succ`에서 {lit}`n_ih✝`은 귀납 가정이고, {lit}`case succ` 전체가 귀납 단계다.

이제 두 목표를 하나씩 살펴보자. {kw}`do` 블록에서 {anchorTerm others}`pure ()`로 ‘아무 일도 하지 않는다’고 표현하듯이 택틱 언어에서도 아무 일도 하지 않는 {kw}`skip`을 쓸 수 있다. 문법상 택틱이 필요하지만 어떤 택틱을 써야 할지 아직 모를 때 유용하다. {kw}`induction` 문 끝에 {kw}`with`를 붙이면 패턴 매칭과 비슷한 구문을 쓸 수 있다.
```anchor plusR_ind_zero_left_2a
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => skip
  | succ n ih => skip
```
두 {kw}`skip` 문에는 각각 메시지가 붙는다. 첫 번째 메시지는 기초 단계를 보여 준다.
```anchorError plusR_ind_zero_left_2a
unsolved goals
case zero
⊢ 0 = Nat.plusR 0 0
```
두 번째 메시지는 귀납 단계를 보여 준다.
```anchorError plusR_ind_zero_left_2b
unsolved goals
case succ
n : Nat
ih : n = Nat.plusR 0 n
⊢ n + 1 = Nat.plusR 0 (n + 1)
```
귀납 단계에서 칼표가 붙은, 직접 사용할 수 없던 이름이 {lit}`succ` 뒤에 적은 이름 {anchorName plusR_ind_zero_left_2a}`n`과 {anchorName plusR_ind_zero_left_2a}`ih`로 바뀌었다.

{kw}`induction`{lit}` ...`{kw}`with` 뒤에 오는 각 경우는 패턴이 아니다. 목표의 이름을 적고 그 뒤에 이름을 원하는 만큼 적는 구문이다. 뒤에 적은 이름은 그 목표에서 도입하는 가정에 붙는다. 가정의 수보다 이름을 많이 적으면 오류가 발생한다.
```anchor plusR_ind_zero_left_3
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => skip
  | succ n ih lots of names => skip
```
```anchorError plusR_ind_zero_left_3
Too many variable names provided at alternative `succ`: 5 provided, but 2 expected
```

먼저 기초 단계를 보자. 재귀 함수에서와 마찬가지로 {kw}`induction` 택틱 안에서도 {kw}`rfl` 택틱으로 이 목표를 증명할 수 있다.
```anchor plusR_ind_zero_left_4
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih => skip
```
재귀 함수로 증명할 때는 타입 표기를 붙여 기대 타입을 이해하기 쉬운 형태로 나타냈다. 택틱 언어에는 목표를 해결하기 쉬운 형태로 바꾸는 방법이 여러 가지 있다. {kw}`unfold` 택틱은 정의된 이름을 그 정의로 바꾼다.
```anchor plusR_ind_zero_left_5
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    unfold Nat.plusR
```
이제 목표에 있는 등식의 우변이 {anchorTerm others}`Nat.plusR 0 (Nat.succ n)`에서 {anchorTerm others}`Nat.plusR 0 n + 1`로 바뀌었다.
```anchorError plusR_ind_zero_left_5
unsolved goals
case succ
n : Nat
ih : n = Nat.plusR 0 n
⊢ n + 1 = Nat.plusR 0 n + 1
```

{anchorName plusR_succ_left (module:=Examples.DependentTypes.Pitfalls)}`congrArg` 같은 함수나 {anchorTerm appendR (module:=Examples.DependentTypes.Pitfalls)}`▸` 같은 연산자를 직접 쓰지 않고도 등식의 증명으로 목표를 변형할 수 있는 택틱이 있다. 대표적인 예가 {kw}`rw`다. 등식의 증명을 리스트로 주면 목표에서 각 등식의 좌변을 우변으로 바꾼다. {anchorName plusR_ind_zero_left_6}`plusR_zero_left`에 적용하면 거의 원하는 결과를 얻는다.
```anchor plusR_ind_zero_left_6
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    unfold Nat.plusR
    rw [ih]
```
다만 치환 방향이 반대다. {anchorName others}`n`을 {anchorTerm others}`Nat.plusR 0 n`으로 바꾸니 목표가 오히려 더 복잡해졌다.
```anchorError plusR_ind_zero_left_6
unsolved goals
case succ
n : Nat
ih : n = Nat.plusR 0 n
⊢ Nat.plusR 0 n + 1 = Nat.plusR 0 (Nat.plusR 0 n) + 1
```
{kw}`rw`을 호출할 때 {anchorName plusR_zero_left_done}`ih` 앞에 왼쪽 화살표를 붙이면 된다. 그러면 등식의 우변을 좌변으로 바꾼다.

```anchor plusR_zero_left_done
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    unfold Nat.plusR
    rw [←ih]
```
이렇게 바꾸면 등식의 양변이 같아지므로 Lean이 알아서 {kw}`rfl`로 마무리한다. 이것으로 증명이 끝났다.

# 택틱 골프
%%%
tag := "tactic-golf"
%%%

지금까지는 택틱 언어의 장점이 두드러지지 않았다. 앞의 증명은 재귀 함수만큼이나 길다. Lean 언어 전체를 쓰던 것을 증명에 특화된 언어로 옮겼을 뿐이다. 하지만 택틱을 잘 쓰면 증명이 짧아지고, 작성하고 고치기도 쉬워진다. 골프에서는 타수가 적을수록 좋듯이, 택틱 골프에서는 증명이 짧을수록 좋다.

{anchorName plusR_zero_left_golf_1}`plusR_zero_left`의 귀납 단계는 단순화 택틱 {tactic}`simp`로 증명할 수 있다. 우선 {tactic}`simp`만 쓰면 달라지는 것이 없다.
```anchor plusR_zero_left_golf_1
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    simp
```
```anchorError plusR_zero_left_golf_1
`simp` made no progress
```
하지만 {tactic}`simp`에 단순화할 때 사용할 정의를 지정할 수 있다. {kw}`rw`처럼 인수를 리스트로 전달한다. {tactic}`simp`에 {anchorName plusR_zero_left_golf_1}`Nat.plusR`의 정의를 사용하도록 지정하면 목표가 더 간단해진다.
```anchor plusR_zero_left_golf_2
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    simp [Nat.plusR]
```
```anchorError plusR_zero_left_golf_2
unsolved goals
case succ
n : Nat
ih : n = Nat.plusR 0 n
⊢ n = Nat.plusR 0 n
```
이제 목표가 귀납 가정과 정확히 일치한다. 단순화기는 간단한 등식을 자동으로 증명할 뿐만 아니라, {anchorTerm others}`Nat.succ A = Nat.succ B` 꼴의 목표를 {anchorTerm others}`A = B`로 바꾸기도 한다. 귀납 가정 {anchorName plusR_zero_left_golf_3}`ih`의 타입이 목표와 정확히 일치하므로 {kw}`exact` 택틱으로 이 가정을 지정하면 된다.

```anchor plusR_zero_left_golf_3
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    simp [Nat.plusR]
    exact ih
```

다만 {kw}`exact`를 쓰면 증명이 작은 변화에도 쉽게 깨진다. 택틱 골프를 하다가 귀납 가정의 이름만 바꾸어도 이 증명은 더 이상 작동하지 않는다. {kw}`assumption` 택틱은 가정 가운데 _하나라도_ 목표와 일치하면 그 가정으로 목표를 해결한다.

```anchor plusR_zero_left_golf_4
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k with
  | zero => rfl
  | succ n ih =>
    simp [Nat.plusR]
    assumption
```

아직은 정의를 펼치고 직접 치환하던 증명만큼 길다. 하지만 {tactic}`simp`가 여러 종류의 목표를 해결할 수 있다는 점을 이용해 증명을 한 단계씩 줄여 보자. 먼저 {kw}`induction` 끝의 {kw}`with`를 생략한다. {kw}`with` 구문은 어떤 경우라도 빠지면 오류를 내고 귀납 증명의 구조를 뚜렷이 보여 주므로 읽기 좋게 증명을 구성할 때 편리하다. 하지만 증명을 줄이려면 좀 더 자유롭게 택틱을 조합할 필요가 있다.

{kw}`with` 없이 {kw}`induction`만 쓰면 증명 상태에 목표 두 개가 생긴다. {kw}`induction`{lit}` ...`{kw}`with`의 각 분기처럼 {kw}`case` 택틱으로 그중 한 목표를 선택할 수 있다. 따라서 다음 증명은 앞의 증명과 동등하다.

```anchor plusR_zero_left_golf_5
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k
  case zero => rfl
  case succ n ih =>
    simp [Nat.plusR]
    assumption
```

목표가 {anchorTerm plusR_zero_left_golf_6a}`k = Nat.plusR 0 k` 하나인 문맥에서 {anchorTerm plusR_zero_left_golf_5}`induction k` 택틱을 실행하면 목표가 두 개 생긴다. 일반적으로 택틱은 오류를 내고 실패하거나, 목표 하나를 받아 새 목표를 0개 이상 만든다. 새 목표는 각각 앞으로 증명할 내용을 나타낸다. 남은 목표가 0개라면 택틱이 성공하여 그 부분의 증명이 끝난 것이다.

{kw}`<;>` 연산자는 택틱 두 개를 인수로 받아 새 택틱을 만든다. {lit}`T1 `{kw}`<;>`{lit}` T2`는 현재 목표에 {lit}`T1`을 적용한 뒤, {lit}`T1`이 만든 _모든_ 목표에 {lit}`T2`를 적용한다. 따라서 여러 종류의 목표를 해결할 수 있는 택틱을 {kw}`<;>`로 새 목표들에 한꺼번에 적용할 수 있다. 그런 택틱의 하나가 {tactic}`simp`다.

{tactic}`simp`는 기초 단계의 증명을 끝내는 동시에 귀납 단계의 목표도 단순화할 수 있다. 이를 {kw}`induction` 및 {kw}`<;>`와 조합하면 증명이 짧아진다.
```anchor plusR_zero_left_golf_6a
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k <;> simp [Nat.plusR]
```
이제 귀납 단계를 단순화한 목표 하나만 남는다.
```anchorError plusR_zero_left_golf_6a
unsolved goals
case succ
n✝ : Nat
a✝ : n✝ = Nat.plusR 0 n✝
⊢ n✝ = Nat.plusR 0 n✝
```
이 목표에서 {kw}`assumption`을 실행하면 증명이 끝난다.

```anchor plusR_zero_left_golf_6
theorem plusR_zero_left (k : Nat) : k = Nat.plusR 0 k := by
  induction k <;> simp [Nat.plusR] <;> assumption
```
여기서는 귀납 가정에 {lit}`ih`라는 이름을 직접 붙인 적이 없으므로 {kw}`exact`로 그 이름을 지정할 수 없다.

처음 증명을 배우는 사람에게는 이렇게 줄인 증명이 더 읽기 쉬운 것은 아니다. 하지만 숙련자는 흔히 {tactic}`simp` 같은 강력한 택틱으로 간단한 경우를 여럿 처리하고, 정작 설명이 필요한 경우에 증명의 본문을 집중한다. 이렇게 작성한 증명은 관련 함수나 데이터 타입을 조금 바꾸어도 그대로 작동할 때가 많다. 택틱 골프를 해 보면 증명을 어떤 방식으로 쓰는 것이 좋을지 판단하는 안목을 기를 수 있다.

# 다른 데이터 타입에 대한 귀납법
%%%
tag := "induction-other-types"
%%%

수학적 귀납법에서는 {anchorName others}`Nat.zero`에 대한 기초 단계와 {anchorName others}`Nat.succ`에 대한 귀납 단계를 증명해 모든 자연수에 대해 명제가 성립함을 보인다. 귀납법의 원리는 다른 데이터 타입에도 적용된다. 재귀 인수가 없는 생성자는 기초 단계에, 재귀 인수가 있는 생성자는 귀납 단계에 대응한다. 이런 데이터 타입을 _귀납적_이라고 부르는 이유가 바로 귀납법으로 증명할 수 있기 때문이다.

이진 트리에 대한 귀납법을 예로 들 수 있다. 어떤 명제가 _모든_ 이진 트리에 대해 성립함을 보이려면 두 단계를 거친다.
 1. {anchorName TreeCtors}`BinTree.leaf`에 대해 명제가 성립함을 보인다. 이것이 기초 단계다.
 2. 임의의 두 트리 {anchorName TreeCtors}`l`과 {anchorName TreeCtors}`r`에 대해 명제가 성립한다고 가정한다. 이때 새로운 데이터 값 {anchorName TreeCtors}`x`를 임의로 골라 만든 {anchorTerm TreeCtors}`BinTree.branch l x r`에 대해서도 명제가 성립함을 보인다. 이것이 _귀납 단계_다. {anchorName TreeCtors}`l`과 {anchorName TreeCtors}`r`에 대해 명제가 성립한다는 두 가정이 _귀납 가정_이다.

{anchorName BinTree_count}`BinTree.count`는 트리에서 가지의 수를 센다.

```anchor BinTree_count
def BinTree.count : BinTree α → Nat
  | .leaf => 0
  | .branch l _ r =>
    1 + l.count + r.count
```
{ref "leading-dot-notation"}[트리를 좌우로 뒤집어]도 가지의 수는 변하지 않는다. 이를 트리에 대한 귀납법으로 증명할 수 있다. 먼저 정리를 서술하고 {kw}`induction`을 적용하자.
```anchor mirror_count_0a
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => skip
  | branch l x r ihl ihr => skip
```
기초 단계에서 보일 것은 잎을 좌우로 뒤집고 가지의 수를 세어도 원래 잎에서 센 것과 같다는 명제다.
```anchorError mirror_count_0a
unsolved goals
case leaf
α : Type
⊢ leaf.mirror.count = leaf.count
```
귀납 단계에서는 왼쪽 부분 트리와 오른쪽 부분 트리를 각각 뒤집어도 가지의 수가 변하지 않는다고 가정한다. 이제 이 두 부분 트리로 만든 가지를 뒤집어도 전체 가지 수가 그대로임을 보여야 한다.
```anchorError mirror_count_0b
unsolved goals
case branch
α : Type
l : BinTree α
x : α
r : BinTree α
ihl : l.mirror.count = l.count
ihr : r.mirror.count = r.count
⊢ (l.branch x r).mirror.count = (l.branch x r).count
```


{anchorName mirror_count_1}`leaf`를 뒤집은 결과는 {anchorName mirror_count_1}`leaf`이므로 기초 단계의 등식은 양변이 정의상 같다. {tactic}`simp`에 {anchorName mirror_count_1}`BinTree.mirror`의 정의를 펼치도록 지정하면 이를 증명할 수 있다.
```anchor mirror_count_1
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr => skip
```
귀납 단계의 목표에는 귀납 가정과 바로 일치하는 부분이 보이지 않는다. {anchorName mirror_count_2}`BinTree.count`와 {anchorName mirror_count_2}`BinTree.mirror`의 정의를 사용해 단순화하면 둘의 관계가 드러난다.
```anchor mirror_count_2
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr =>
    simp [BinTree.mirror, BinTree.count]
```
```anchorError mirror_count_2
unsolved goals
case branch
α : Type
l : BinTree α
x : α
r : BinTree α
ihl : l.mirror.count = l.count
ihr : r.mirror.count = r.count
⊢ 1 + r.mirror.count + l.mirror.count = 1 + l.count + r.count
```
두 귀납 가정으로 목표의 좌변을 치환하면 우변과 거의 같은 모양이 된다.
```anchor mirror_count_3
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr =>
    simp [BinTree.mirror, BinTree.count]
    rw [ihl, ihr]
```
```anchorError mirror_count_3
unsolved goals
case branch
α : Type
l : BinTree α
x : α
r : BinTree α
ihl : l.mirror.count = l.count
ihr : r.mirror.count = r.count
⊢ 1 + r.count + l.count = 1 + l.count + r.count
```

{tactic}`simp` 택틱에 {anchorTerm mirror_count_4}`+arith` 옵션을 주면 산술 항등식을 더 활용할 수 있다. 이것만으로 남은 목표를 증명할 수 있다.

```anchor mirror_count_4
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr =>
    simp [BinTree.mirror, BinTree.count]
    rw [ihl, ihr]
    simp +arith
```

단순화기에는 펼칠 정의뿐 아니라 등식의 증명 이름도 전달할 수 있다. 단순화기는 목표를 단순화할 때 이 등식으로 치환한다. 따라서 {anchorName mirror_count_5}`BinTree.mirror_count`를 다음과 같이 쓸 수도 있다.

```anchor mirror_count_5
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr =>
    simp +arith [BinTree.mirror, BinTree.count, ihl, ihr]
```
증명이 복잡해지면 가정의 이름을 일일이 나열하기가 번거롭다. 이름을 명시하면 여러 하위 목표에 같은 증명 단계를 재사용하기도 어렵다. {tactic}`simp`나 {kw}`simp +arith`에 인수 {lit}`*`를 주면 목표를 단순화하거나 해결할 때 _모든_ 가정을 사용한다. 따라서 증명을 다음과 같이 써도 된다.

```anchor mirror_count_6
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t with
  | leaf => simp [BinTree.mirror]
  | branch l x r ihl ihr =>
    simp +arith [BinTree.mirror, BinTree.count, *]
```
두 분기 모두 단순화기를 사용하므로 증명을 더 줄일 수 있다.

```anchor mirror_count_7
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t <;> simp +arith [BinTree.mirror, BinTree.count, *]
```

# {lit}`grind` 택틱
%%%
tag := "grind"
%%%

{tactic}`grind` 택틱은 많은 정리를 자동으로 증명한다. {tactic}`simp`처럼 추가로 사용할 사실이나 펼칠 함수를 리스트로 전달할 수 있다. {tactic}`simp`과 달리 지역 가정은 자동으로 고려한다. 또한 {tactic}`grind`는 특정 수학 분야의 성질을 이용해 추론하는 기능이 있어 {tactic}`simp`의 산술 기능보다 훨씬 강력하다. {anchorName mirror_count_8}`BinTree.mirror_count`의 증명을 {tactic}`grind`로 다시 작성해 보자.
```anchor mirror_count_8
theorem BinTree.mirror_count (t : BinTree α) :
    t.mirror.count = t.count := by
  induction t <;> grind [BinTree.mirror, BinTree.count]
```

이 책의 증명은 대체로 간단해서 {tactic}`grind`의 위력이 온전히 드러날 기회는 드물다. 그래도 뒤에서 살펴볼 증명 몇 가지에서는 요긴하게 쓰인다.

# 연습문제
%%%
tag := "tactics-induction-proofs-exercises"
%%%

 * {kw}`induction`{lit}` ...`{kw}`with` 택틱으로 {anchorName plusR_succ_left (module:=Examples.DependentTypes.Pitfalls)}`plusR_succ_left`를 증명하라.
 * {kw}`<;>`를 사용해 {anchorName plusR_succ_left (module:=Examples.DependentTypes.Pitfalls)}`plusR_succ_left`의 증명을 한 줄로 다시 작성하라.
 * 리스트에 대한 귀납법으로 리스트 이어 붙이기의 결합 법칙을 증명하라.
   ```anchorTerm ex
   theorem List.append_assoc (xs ys zs : List α) :
       xs ++ (ys ++ zs) = (xs ++ ys) ++ zs
   ```
