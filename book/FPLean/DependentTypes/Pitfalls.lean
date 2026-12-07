module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes.Pitfalls"

#doc (Manual) "의존 타입 프로그래밍에서 주의할 점" =>
%%%
file := "Pitfalls-of-Programming-with-Dependent-Types"
tag := "dependent-type-pitfalls"
%%%

의존 타입은 표현력이 낮은 타입 시스템이 기술하지 못하는 차이까지 나타낼 수 있다. 그만큼 타입 검사기가 받아들일 수 있는 유용한 프로그램이 늘어난다. 동시에 명세를 아주 세밀하게 표현할 수 있으므로 잘못된 프로그램을 더 많이 걸러 낼 수도 있다. 다만 이런 표현력에는 대가가 따른다.

{anchorName Row (module:=Examples.DependentTypes.DB)}`Row`처럼 타입을 반환하는 함수의 내부 구현과 그 함수가 만드는 타입이 밀접하게 얽히는 데에는 더 일반적인 어려움이 숨어 있다. 타입에서 함수를 쓰기 시작하면 인터페이스와 구현의 경계가 흐려진다는 점이다. 보통은 함수의 타입 시그니처와 입력에 따른 출력이 그대로이면 자유롭게 리팩터링할 수 있다. 호출하는 코드를 깨뜨리지 않고 알고리즘이나 자료구조를 더 효율적인 것으로 바꾸거나, 버그를 고치거나, 코드를 더 읽기 쉽게 다듬을 수 있다. 하지만 함수를 타입 안에서 쓰면 그 구현이 타입의 일부가 되고, 결국 다른 프로그램이 의존하는 _인터페이스_의 일부가 된다.

예를 들어 {anchorName plusL}`Nat`의 덧셈을 구현하는 두 함수를 살펴보자. {anchorName plusL}`Nat.plusL`은 첫 번째 인수를 따라 재귀 호출한다.

```anchor plusL
def Nat.plusL : Nat → Nat → Nat
  | 0, k => k
  | n + 1, k => plusL n k + 1
```
반면 {anchorName plusR}`Nat.plusR`는 두 번째 인수를 따라 재귀 호출한다.

```anchor plusR
def Nat.plusR : Nat → Nat → Nat
  | n, 0 => n
  | n, k + 1 => plusR n k + 1
```
두 구현은 모두 수학적 덧셈의 의미에 충실하므로 같은 인수를 주면 같은 결과를 반환한다.

하지만 타입 안에서 쓰면 두 구현의 인터페이스는 사뭇 달라진다. 예를 들어 두 {anchorName appendL}`Vect`를 이어 붙이는 함수를 생각해 보자. 결과는 두 인수의 길이를 더한 길이의 {anchorName appendL}`Vect`여야 한다. {anchorName appendL}`Vect`는 본질적으로 타입에 정보가 더 담긴 {anchorName moreNames}`List`이므로 {anchorName moreNames}`List.append`에서처럼 첫 번째 인수에 패턴 매칭하고 재귀 호출하면 자연스럽다. 먼저 타입 시그니처와 패턴을 쓰고 각 분기에 자리표시자를 넣으면 메시지가 두 개 나온다.
```anchor appendL1
def appendL : Vect α n → Vect α k → Vect α (n.plusL k)
  | .nil, ys => _
  | .cons x xs, ys => _
```
{anchorName moreNames}`nil` 분기의 첫 번째 메시지는 자리표시자에 길이가 {lit}`plusL 0 k`인 {anchorName appendL}`Vect`를 넣어야 한다고 알려 준다.
```anchorError appendL1
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
ys : Vect α k
⊢ Vect α (Nat.plusL 0 k)
```
{anchorName moreNames}`cons` 분기의 두 번째 메시지는 자리표시자에 길이가 {lit}`plusL (n✝ + 1) k`인 {anchorName appendL}`Vect`를 넣어야 한다고 알려 준다.
```anchorError appendL2
don't know how to synthesize placeholder
context:
α : Type u_1
n k n✝ : Nat
x : α
xs : Vect α n✝
ys : Vect α k
⊢ Vect α ((n✝ + 1).plusL k)
```
{lit}`n` 뒤의 기호를 ‘대거’(dagger)라고 한다. Lean이 내부에서 만들어 낸 이름이라는 표시다. 첫 번째 {anchorName appendL1}`Vect`에 패턴 매칭하면 내부적으로 첫 번째 {anchorName plusL}`Nat` 값도 함께 구체화된다. {anchorName moreNames}`cons` 생성자의 인덱스가 {anchorTerm Vect (module:=Examples.DependentTypes)}`n + 1`이고 {anchorName appendL}`Vect`의 꼬리 길이는 {anchorTerm Vect (module:=Examples.DependentTypes)}`n`이기 때문이다. 여기서 {lit}`n✝`는 인수 {anchorName appendL1}`n`보다 하나 작은 {anchorName moreNames}`Nat` 값을 나타낸다.

# 정의적 등식
%%%
tag := "definitional-equality"
%%%

{anchorName appendL3}`plusL`의 정의에는 {anchorTerm plusL}`0, k => k` 분기가 있다. 첫 번째 자리표시자의 길이에 이 분기가 적용되므로 밑줄의 타입 {anchorTerm moreNames}`Vect α (Nat.plusL 0 k)`를 {anchorTerm moreNames}`Vect α k`로 써도 된다. 마찬가지로 {anchorName plusL}`plusL`에는 {anchorTerm plusL}`n + 1, k => plusL n k + 1` 분기가 있으므로 두 번째 밑줄의 타입은 {lit}`Vect α (plusL n✝ k + 1)`로 써도 동등하다.

내부에서 일어나는 일을 드러내려면 먼저 {anchorName plusL}`Nat` 인수를 명시적으로 써 보자. 프로그램에 이름을 직접 쓰고 나면 오류 메시지의 이름에서도 대거가 사라진다.
```anchor appendL3
def appendL : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusL k)
  | 0, k, .nil, ys => _
  | n + 1, k, .cons x xs, ys => _
```
```anchorError appendL3
don't know how to synthesize placeholder
context:
α : Type u_1
k : Nat
ys : Vect α k
⊢ Vect α (Nat.plusL 0 k)
```
```anchorError appendL4
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α ((n + 1).plusL k)
```
밑줄에 단순화한 타입을 명시해도 타입 오류가 나지 않는다. 프로그램에 적은 타입이 Lean이 스스로 찾아낸 타입과 동등하다는 뜻이다.
```anchor appendL5
def appendL : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusL k)
  | 0, k, .nil, ys => (_ : Vect α k)
  | n + 1, k, .cons x xs, ys => (_ : Vect α (n.plusL k + 1))
```
```anchorError appendL5
don't know how to synthesize placeholder
context:
α : Type u_1
k : Nat
ys : Vect α k
⊢ Vect α k
```
```anchorError appendL6
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α (n.plusL k + 1)
```

첫 번째 분기에 필요한 타입은 {anchorTerm appendL5}`Vect α k`이고 {anchorName appendL5}`ys`의 타입이 바로 그것이다. 빈 리스트에 다른 리스트를 이어 붙이면 두 번째 리스트가 그대로 나오는 것과 같다. 첫 번째 밑줄을 {anchorName appendL7}`ys`로 채우면 이제 밑줄은 하나만 남는다.
```anchor appendL7
def appendL : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusL k)
  | 0, k, .nil, ys => ys
  | n + 1, k, .cons x xs, ys => (_ : Vect α (n.plusL k + 1))
```
```anchorError appendL7
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α (n.plusL k + 1)
```

여기서 중요한 일이 일어났다. Lean이 {anchorTerm moreNames}`Vect α (Nat.plusL 0 k)`를 기대한 자리에 {anchorTerm moreNames}`Vect α k`를 받았다. 그런데 {anchorName plusL}`Nat.plusL`는 {kw}`abbrev`가 아니므로 타입 검사 중에 실행될 이유가 없어 보인다. 무슨 일이 일어난 걸까?

Lean이 타입 검사 중에 하는 일은 {kw}`abbrev`를 펼치는 데 그치지 않는다. 한 타입의 식을 다른 타입이 필요한 자리에 쓸 수 있을 만큼 두 타입이 동등한지 확인할 때 계산을 하기도 한다. 이 미묘한 성질을 *정의적 등식*(definitional equality)이라고 한다.

표기가 같은 두 타입은 당연히 정의적으로 같다. {anchorName moreNames}`Nat`과 {anchorName moreNames}`Nat`, 또는 {anchorTerm moreNames}`List String`과 {anchorTerm moreNames}`List String`은 각각 같은 타입이다. 서로 다른 데이터 타입으로 만든 구체적인 타입은 같지 않으므로 {anchorTerm moreNames}`List Nat`과 {anchorName moreNames}`Int`는 다르다. 내부에 바인딩된 이름만 다른 타입도 같다. 그래서 {anchorTerm moreNames}`(n : Nat) → Vect String n`와 {anchorTerm moreNames}`(k : Nat) → Vect String k`는 같은 타입이다. 타입에는 보통 데이터도 들어가므로 데이터가 언제 정의적으로 같은지도 정해야 한다. 같은 생성자를 같은 방식으로 쓴 값은 같다. 따라서 {anchorTerm moreNames}`0`과 {anchorTerm moreNames}`0`이 같고 {anchorTerm moreNames}`[5, 3, 1]`과 {anchorTerm moreNames}`[5, 3, 1]`이 같다.

하지만 타입에는 함수 화살표, 데이터 타입, 생성자 외에도 _변수_와 _함수_가 들어갈 수 있다. 변수의 정의적 등식은 비교적 간단하다. 변수는 자기 자신과만 같으므로 {anchorTerm moreNames}`(n k : Nat) → Vect Int n`와 {anchorTerm moreNames}`(n k : Nat) → Vect Int k`는 정의적으로 같지 않다. 반면 함수는 더 복잡하다. 수학에서는 두 함수의 입력에 따른 출력이 모두 같으면 같은 함수로 보지만 이를 효율적으로 검사할 알고리즘은 없다. 정의적 등식은 애초에 Lean이 두 타입을 서로 바꿔 써도 되는지 검사하기 위해 쓴다. 두 함수가 모두 {kw}`fun` 식이고 그 본문이 정의적으로 같으면 Lean은 두 함수가 정의적으로 같다고 판단한다. 즉 정의적 등식을 기대하려면 _같은 보조 함수_를 호출하는 _같은 알고리즘_을 써야 한다. 보통은 이것만으로 큰 도움이 되지 않으므로 함수의 정의적 등식은 주로 두 타입에 똑같은 함수가 등장할 때 이용한다.

타입 안에서 함수를 _호출_하면 정의적 등식을 검사할 때 그 호출을 축약할 수도 있다. {anchorTerm moreNames}`1 + 4`와 {anchorTerm moreNames}`3 + 2`가 정의적으로 같으므로 타입 {anchorTerm moreNames}`Vect String (1 + 4)`와 {anchorTerm moreNames}`Vect String (3 + 2)`도 정의적으로 같다. 두 식을 {anchorTerm moreNames}`5`로 축약한 다음 생성자 규칙을 다섯 번 적용하면 등식을 확인할 수 있다. 함수를 데이터에 적용한 두 식은 먼저 이미 같은 식인지 살펴본다. {anchorTerm moreNames}`["a", "b"] ++ ["c"]`가 {anchorTerm moreNames}`["a", "b"] ++ ["c"]`와 같다는 것을 확인하려고 굳이 축약할 필요는 없다. 이미 같지 않다면 함수를 호출해 식을 그 값으로 바꾸고 다시 검사한다.

모든 함수 인수가 구체적인 데이터인 것은 아니다. 예를 들어 타입에는 {anchorName moreNames}`zero`와 {anchorName moreNames}`succ` 생성자를 직접 조합해 만든 형태가 아닌 {anchorName moreNames}`Nat` 값도 들어갈 수 있다. 타입 {anchorTerm moreFun}`(n : Nat) → Vect String n`에서 변수 {anchorName moreFun}`n`은 {anchorName moreFun}`Nat` 값이지만, 함수를 호출하기 전에는 그것이 _어떤_ {anchorName moreFun}`Nat` 값인지 알 수 없다. 실제로 함수를 처음에는 {anchorTerm moreNames}`0`으로, 다음에는 {anchorTerm moreNames}`17`로, 그다음에는 {anchorTerm moreNames}`33`으로 호출할 수도 있다. {anchorName appendL}`appendL`의 정의에서 보았듯이 {anchorName moreFun}`Nat` 타입의 변수도 {anchorName appendL}`plusL` 같은 함수에 넘길 수 있다. 실제로 {anchorTerm moreFun}`(n : Nat) → Vect String n`와 {anchorTerm moreNames}`(n : Nat) → Vect String (Nat.plusL 0 n)`는 정의적으로 같은 타입이다.

{anchorName againFun}`n`과 {anchorTerm againFun}`Nat.plusL 0 n`이 정의적으로 같은 이유는 {anchorName plusL}`plusL`가 _첫 번째_ 인수에 패턴 매칭하기 때문이다. 여기서 문제가 생긴다. 0은 덧셈의 왼쪽 항등원이면서 오른쪽 항등원이어야 하는데도 {anchorTerm moreFun}`(n : Nat) → Vect String n`와 {anchorTerm stuckFun}`(n : Nat) → Vect String (Nat.plusL n 0)`는 정의적으로 _같지 않다_. 패턴 매칭이 변수에 이르면 거기서 막히기 때문이다. {anchorName stuckFun}`n`의 실제 값을 알기 전에는 {anchorTerm stuckFun}`Nat.plusL n 0`에서 어느 분기를 택해야 할지 알 수 없다.

질의 예제의 {anchorName Row (module:=Examples.DependentTypes.DB)}`Row` 함수에서도 같은 문제가 나타난다. {anchorName RowStuck (module:=Examples.DependentTypes.DB)}`Row`의 정의가 원소 하나인 리스트와 원소가 두 개 이상인 리스트를 구분하므로 타입 {anchorTerm RowStuck (module:=Examples.DependentTypes.DB)}`Row (c :: cs)`는 어느 데이터 타입으로도 축약되지 않는다. 변수 {anchorName RowStuck (module:=Examples.DependentTypes.DB)}`cs`를 구체적인 {anchorName moreNames}`List` 생성자와 대조하려는 지점에서 계산이 막힌다. 그래서 {anchorName RowStuck (module:=Examples.DependentTypes.DB)}`Row`를 분해하거나 구성하는 거의 모든 함수가 {anchorName RowStuck (module:=Examples.DependentTypes.DB)}`Row` 자체와 같은 세 경우로 패턴 매칭해야 한다. 그래야 계산이 다시 진행되어 패턴 매칭이나 생성자 적용에 필요한 구체적인 타입이 드러난다.

{anchorName appendL8}`appendL`의 남은 분기에는 {lit}`Vect α (Nat.plusL n k + 1)`가 필요하다. 인덱스의 {lit}`+ 1`을 보면 다음 단계에 {anchorName consNotLengthN (module:=Examples.DependentTypes)}`Vect.cons`를 써 볼 만하다.
```anchor appendL8
def appendL : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusL k)
  | 0, k, .nil, ys => ys
  | n + 1, k, .cons x xs, ys => .cons x (_ : Vect α (n.plusL k))
```
```anchorError appendL8
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α (n.plusL k)
```
{anchorName appendL9}`appendL`를 재귀 호출하면 원하는 길이의 {anchorName appendL9}`Vect`를 만들 수 있다.

```anchor appendL9
def appendL : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusL k)
  | 0, k, .nil, ys => ys
  | n + 1, k, .cons x xs, ys => .cons x (appendL n k xs ys)
```
함수가 완성되었으니 {anchorName appendL9}`n`과 {anchorName appendL9}`k`에 대한 명시적 매칭을 없애 보자. 함수가 더 읽기 쉬워지고 호출하기도 편해진다.

```anchor appendL
def appendL : Vect α n → Vect α k → Vect α (n.plusL k)
  | .nil, ys => ys
  | .cons x xs, ys => .cons x (appendL xs ys)
```

정의적 등식으로 타입을 비교한다는 것은 함수 정의의 내부 구현을 비롯해 그 비교에 관여하는 모든 것이 의존 타입과 인덱스를 갖는 타입족을 쓰는 프로그램의 _인터페이스_가 된다는 뜻이다. 타입 안에 함수 구현이 드러나면 그 함수를 리팩터링했을 때 사용하던 프로그램이 더 이상 타입 검사를 통과하지 못할 수 있다. 특히 {anchorName appendL}`appendL`의 타입에서 {anchorName appendL}`plusL`을 쓰므로 {anchorName appendL}`plusL`의 정의를 바깥에서 볼 때 그와 동등한 {anchorName plusR}`plusR`로 교체할 수 없다.

# 덧셈에서 계산이 막힐 때
%%%
tag := "stuck-addition"
%%%

이번에는 이어 붙이는 함수를 {anchorName appendR}`plusR`로 정의하면 어떻게 될까? 앞에서처럼 길이를 명시하고 각 분기에 밑줄을 넣어 시작하면 다음 메시지에서 단서를 얻을 수 있다.
```anchor appendR1
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusR k)
  | 0, k, .nil, ys => _
  | n + 1, k, .cons x xs, ys => _
```
```anchorError appendR1
don't know how to synthesize placeholder
context:
α : Type u_1
k : Nat
ys : Vect α k
⊢ Vect α (Nat.plusR 0 k)
```
```anchorError appendR2
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α ((n + 1).plusR k)
```
하지만 첫 번째 자리표시자에 타입 {anchorTerm appendR3}`Vect α k`를 명시하려고 하면 타입 불일치 오류가 난다.
```anchor appendR3
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusR k)
  | 0, k, .nil, ys => (_ : Vect α k)
  | n + 1, k, .cons x xs, ys => _
```
```anchorError appendR3
Type mismatch
  ?m.11
has type
  Vect α k
but is expected to have type
  Vect α (Nat.plusR 0 k)
```
{anchorTerm plusRinfo}`Nat.plusR 0 k`와 {anchorName plusRinfo}`k`가 정의적으로 _같지 않다_는 오류다.

:::paragraph
그 이유는 {anchorName plusR}`plusR`의 정의에 있다.

```anchor plusR
def Nat.plusR : Nat → Nat → Nat
  | n, 0 => n
  | n, k + 1 => plusR n k + 1
```
이 함수는 두 번째 인수에 패턴 매칭한다. 그 자리에 변수 {anchorName plusRinfo}`k`가 있으므로 축약이 진행되지 않는다. Lean 표준 라이브러리의 {anchorName plusRinfo}`Nat.add`도 {anchorName plusRinfo}`plusL`이 아니라 {anchorName plusRinfo}`plusR`와 동등하므로 여기서 쓰려고 하면 같은 어려움을 겪는다.
```anchor appendR4
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n + k)
  | 0, k, .nil, ys => (_ : Vect α k)
  | n + 1, k, .cons x xs, ys => _
```
```anchorError appendR4
Type mismatch
  ?m.15
has type
  Vect α k
but is expected to have type
  Vect α (0 + k)
```

덧셈이 변수에서 _막혔다_. 계산을 다시 진행하려면 {ref "equality-and-ordering"}[명제적 등식]이 필요하다.
:::

# 명제적 등식
%%%
tag := "propositional-equality"
%%%

*명제적 등식*(propositional equality)은 두 식이 같다는 수학적 진술이다. 정의적 등식은 필요할 때 Lean이 알아서 검사해 주지만 명제적 등식을 주장하려면 명시적인 증명이 있어야 한다. 등식 명제를 증명하고 나면 프로그램 안에서 타입에 나타나는 등식의 한쪽을 다른 쪽으로 바꿀 수 있다. 그러면 막혔던 타입 검사가 다시 진행될 수 있다.

정의적 등식에 제약이 많은 이유는 알고리즘으로 검사할 수 있어야 하기 때문이다. 명제적 등식은 훨씬 풍부하다. 컴퓨터는 주어진 증명이 올바른지 검사할 수 있지만 일반적인 두 식이 명제적으로 같은지를 스스로 판정할 수는 없다. 두 가지 등식은 사람과 기계 사이의 분업을 나타낸다. 가장 단순한 등식은 정의적 등식으로 자동 확인하므로 사람은 명제적 등식에서 나타나는 흥미로운 문제에 집중할 수 있다. 마찬가지로 타입 검사기는 정의적 등식을 자동으로 적용하지만 명제적 등식은 프로그래머가 명시적으로 사용해야 한다.


{ref "props-proofs-indexing"}[명제, 증명, 인덱스로 원소 찾기]에서는 몇몇 등식 명제를 {tactic}`decide`로 증명했다. 그 등식들은 모두 이미 정의적으로 같은 두 식에 대한 명제적 등식이었다. 보통 명제적 등식을 증명할 때는 먼저 양변이 정의적으로 같아지거나 이미 증명한 등식을 쓸 수 있는 형태가 되도록 바꾼다. 그런 다음 {tactic}`decide`나 {tactic}`simp` 같은 도구로 단순해진 경우를 처리한다. {tactic}`simp` 택틱은 꽤 강력하다. 내부에서 빠른 자동화 도구들을 사용해 증명을 구성한다. 이보다 간단한 {kw}`rfl` 택틱은 정의적 등식을 이용해 명제적 등식을 증명한다. {kw}`rfl`은 모든 것이 자기 자신과 같다는 성질인 _반사성_(reflexivity)을 줄인 이름이다.

{anchorName appendR}`appendR`의 계산을 진행하려면 {anchorTerm plusR_zero_left1}`k = Nat.plusR 0 k`라는 증명이 필요하다. {anchorName plusR}`plusR`가 두 번째 인수의 변수에서 막혀 있으므로 이는 정의적 등식이 아니다. 계산하려면 {anchorName plusR_zero_left1}`k`가 구체적인 생성자 형태로 드러나야 한다. 바로 이럴 때 패턴 매칭을 쓴다.

:::paragraph
{anchorName plusR_zero_left1}`k`는 _어떤_ {anchorName plusR_zero_left1}`Nat` 값이든 될 수 있으므로, _모든_ {anchorName plusR_zero_left1}`k`에 대해 {anchorTerm plusR_zero_left1}`k = Nat.plusR 0 k`라는 증거를 돌려주는 함수가 필요하다. 즉 등식의 증명을 반환하는 타입 {anchorTerm plusR_zero_left1}`(k : Nat) → k = Nat.plusR 0 k`의 함수다. 우선 패턴과 자리표시자를 적고 시작하면 다음 메시지가 나온다.
```anchor plusR_zero_left1
def plusR_zero_left : (k : Nat) → k = Nat.plusR 0 k
  | 0 => _
  | k + 1 => _
```
```anchorError plusR_zero_left1
don't know how to synthesize placeholder
context:
⊢ 0 = Nat.plusR 0 0
```
```anchorError plusR_zero_left2
don't know how to synthesize placeholder
context:
k : Nat
⊢ k + 1 = Nat.plusR 0 (k + 1)
```
패턴 매칭으로 {anchorName plusR_zero_left1}`k`를 {anchorTerm plusR_zero_left1}`0`으로 구체화하고 나니 첫 번째 자리표시자는 정의적으로 성립하는 등식의 증거를 요구한다. {kw}`rfl` 택틱으로 처리하면 두 번째 자리표시자만 남는다.
```anchor plusR_zero_left3
def plusR_zero_left : (k : Nat) → k = Nat.plusR 0 k
  | 0 => by rfl
  | k + 1 => _
```
:::

두 번째 자리표시자는 조금 더 까다롭다. {anchorTerm plusRStep}`Nat.plusR 0 k + 1`과 {anchorTerm plusRStep}`Nat.plusR 0 (k + 1)`는 정의적으로 같다. 따라서 목표를 {anchorTerm plusR_zero_left4}`k + 1 = Nat.plusR 0 k + 1`로 써도 된다.
```anchor plusR_zero_left4
def plusR_zero_left : (k : Nat) → k = Nat.plusR 0 k
  | 0 => by rfl
  | k + 1 => (_ : k + 1 = Nat.plusR 0 k + 1)
```
```anchorError plusR_zero_left4
don't know how to synthesize placeholder
context:
k : Nat
⊢ k + 1 = Nat.plusR 0 k + 1
```

:::paragraph
등식 양변의 {anchorTerm plusR_zero_left4}`+ 1` 아래에는 지금 정의하는 함수가 반환하는 바로 그 형태의 등식이 있다. 즉 {anchorName plusR_zero_left4}`k`에 대한 재귀 호출은 {anchorTerm plusR_zero_left4}`k = Nat.plusR 0 k`라는 증거를 반환한다. 같은 값은 함수의 인수 자리에 넣어도 같아야 한다. 즉 {anchorTerm congr}`x = y`이면 {anchorTerm congr}`f x = f y`이다. 표준 라이브러리의 {anchorName congr}`congrArg`는 함수와 등식의 증명을 받아 양변에 그 함수를 적용한 새 등식의 증명을 반환한다. 여기서 적용할 함수는 {anchorTerm plusR_zero_left_done}`(· + 1)`이다.

```anchor plusR_zero_left_done
def plusR_zero_left : (k : Nat) → k = Nat.plusR 0 k
  | 0 => by rfl
  | k + 1 =>
    congrArg (· + 1) (plusR_zero_left k)
```
:::

:::paragraph
이것은 명제의 증명이므로 {kw}`theorem`으로 선언하는 것이 적절하다.

```anchor plusR_zero_left_thm
theorem plusR_zero_left : (k : Nat) → k = Nat.plusR 0 k
  | 0 => by rfl
  | k + 1 =>
    congrArg (· + 1) (plusR_zero_left k)
```
:::

프로그램에서 명제적 등식을 적용하려면 오른쪽을 향한 삼각형 연산자 {anchorTerm appendRsubst}`▸`를 쓴다. 이 연산자에 첫 번째 인수로 등식의 증명을, 두 번째 인수로 다른 식을 주면 두 번째 인수의 타입에서 등식 한쪽에 해당하는 부분을 다른 쪽으로 바꾼다. 따라서 다음 정의에는 타입 오류가 없다.
```anchor appendRsubst
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusR k)
  | 0, k, .nil, ys => plusR_zero_left k ▸ (_ : Vect α k)
  | n + 1, k, .cons x xs, ys => _
```
첫 번째 자리표시자의 기대 타입은 다음과 같다.
```anchorError appendRsubst
don't know how to synthesize placeholder
context:
α : Type u_1
k : Nat
ys : Vect α k
⊢ Vect α k
```
이제 {anchorName appendR5}`ys`로 채울 수 있다.
```anchor appendR5
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusR k)
  | 0, k, .nil, ys => plusR_zero_left k ▸ ys
  | n + 1, k, .cons x xs, ys => _
```

남은 자리표시자를 채우려면 다른 덧셈 하나의 계산도 다시 진행시켜야 한다.
```anchorError appendR5
don't know how to synthesize placeholder
context:
α : Type u_1
n k : Nat
x : α
xs : Vect α n
ys : Vect α k
⊢ Vect α ((n + 1).plusR k)
```
이번에 증명할 명제는 {anchorTerm plusR_succ_left}`Nat.plusR (n + 1) k = Nat.plusR n k + 1`이다. 이 등식을 {anchorTerm appendRsubst}`▸`와 함께 쓰면 {anchorTerm appendRsubst}`+ 1`을 식의 가장 바깥으로 꺼내 {anchorName Vect}`cons`의 인덱스와 일치시킬 수 있다.

증명은 {anchorName appendR}`plusR`의 두 번째 인수인 {anchorName appendR5}`k`에 패턴 매칭하는 재귀 함수다. {anchorName appendR5}`plusR` 자체가 두 번째 인수에 패턴 매칭하므로 증명에서도 그 인수에 패턴 매칭하면 막혔던 계산이 진행되고 함수가 어떻게 계산되는지 드러난다. 증명의 뼈대는 {anchorName appendR}`plusR_zero_left`와 매우 비슷하다.
```anchor plusR_succ_left_0
theorem plusR_succ_left (n : Nat) :
    (k : Nat) → Nat.plusR (n + 1) k = Nat.plusR n k + 1
  | 0 => by rfl
  | k + 1 => _
```

남은 경우의 타입은 {anchorTerm congr}`Nat.plusR (n + 1) k + 1 = Nat.plusR n (k + 1) + 1`과 정의적으로 같으므로 {anchorName plusR_zero_left_thm}`plusR_zero_left`에서처럼 {anchorName congr}`congrArg`로 해결할 수 있다.
```anchorError plusR_succ_left_2
don't know how to synthesize placeholder
context:
n k : Nat
⊢ (n + 1).plusR (k + 1) = n.plusR (k + 1) + 1
```
이렇게 완성한 증명은 다음과 같다.

```anchor plusR_succ_left
theorem plusR_succ_left (n : Nat) :
    (k : Nat) → Nat.plusR (n + 1) k = Nat.plusR n k + 1
  | 0 => by rfl
  | k + 1 => congrArg (· + 1) (plusR_succ_left n k)
```

이 증명으로 {anchorName appendR}`appendR`의 두 번째 분기에서도 막힌 계산을 진행시킬 수 있다.

```anchor appendR
def appendR : (n k : Nat) → Vect α n → Vect α k → Vect α (n.plusR k)
  | 0, k, .nil, ys =>
    plusR_zero_left k ▸ ys
  | n + 1, k, .cons x xs, ys =>
    plusR_succ_left n k ▸ .cons x (appendR n k xs ys)
```
{anchorName appendR}`appendR`의 길이 인수들을 다시 암시적으로 만들면 더는 증명에 직접 쓸 이름이 없다. 하지만 타입을 일치시킬 수 있는 값은 정해져 있으므로 Lean의 타입 검사기가 필요한 정보를 이용해 내부적으로 채울 수 있다.

```anchor appendRImpl
def appendR : Vect α n → Vect α k → Vect α (n.plusR k)
  | .nil, ys => plusR_zero_left _ ▸ ys
  | .cons x xs, ys => plusR_succ_left _ _ ▸ .cons x (appendR xs ys)
```

# 장단점
%%%
tag := "dependent-types-pros-and-cons"
%%%

인덱스를 갖는 타입족에는 중요한 성질이 있다. 패턴 매칭이 정의적 등식에 영향을 준다는 점이다. 예를 들어 {anchorTerm Vect}`Vect`에 대한 {kw}`match` 식의 {anchorName Vect}`nil` 분기에 들어가면 길이는 그 자리에서 {anchorTerm moreNames}`0`이 _된다_. 정의적 등식은 언제나 적용되며 따로 호출할 필요가 없어 무척 편리하다.

하지만 의존 타입과 패턴 매칭에서 정의적 등식을 활용하는 데는 소프트웨어 공학상의 단점도 있다. 첫째, 타입 안에서 계산이 잘 되도록 함수를 특별히 작성해야 하는데 그런 함수가 가장 효율적인 알고리즘을 쓰는 것은 아닐 수 있다. 타입에서 함수를 사용해 구현을 드러내면 그 구현이 인터페이스의 일부가 되어 이후의 리팩터링이 어려워진다. 둘째, 정의적 등식을 검사하는 데 시간이 걸릴 수 있다. 함수가 복잡하고 여러 추상화 계층을 거치면 Lean은 두 식이 정의적으로 같은지 확인하려고 많은 코드를 실행해야 할 수도 있다. 셋째, 정의적 등식 검사에 실패했을 때 나오는 오류 메시지가 늘 이해하기 쉬운 것은 아니다. 메시지에 함수 내부의 식이 나타나면 어디서 나온 식인지 알아보기 어렵다. 마지막으로 단순하지 않은 불변 조건을 인덱스를 갖는 타입족과 의존 타입 함수들로 표현하면 작은 변화에도 코드가 깨지기 쉽다. 함수가 축약되는 방식이 필요한 정의적 등식을 제공하지 못한다는 사실을 뒤늦게 발견해 앞선 정의부터 바꿔야 하는 경우도 많다. 그렇다고 프로그램 곳곳에 등식 증명을 명시하면 코드가 무척 다루기 힘들어질 수 있다.

일반적인 Lean 코드에서는 인덱스를 갖는 데이터 타입을 그리 자주 쓰지 않는다. 중요한 불변 조건은 대개 서브타입과 명시적인 명제로 보장한다. 이런 접근에서는 증명을 많이 쓰고 정의적 등식에는 별로 의존하지 않는다. 대화형 정리 증명기에 걸맞게 Lean은 명시적인 증명을 편리하게 작성하도록 설계되었다. 대부분의 경우에는 이 방법을 먼저 고려하는 편이 좋다.

그렇더라도 인덱스를 갖는 타입족을 이해하는 일은 중요하다. {anchorName plusR_zero_left_thm}`plusR_zero_left`와 {anchorName plusR_succ_left}`plusR_succ_left` 같은 재귀 함수는 사실 _수학적 귀납법에 의한 증명_이다. 재귀의 기저 경우는 귀납법의 기저 경우에 대응하고, 재귀 호출은 귀납 가설을 적용하는 일에 해당한다. 더 일반적으로 Lean에서는 새 명제를 증거에 대한 귀납적 타입으로 정의하는 일이 흔하며 이 타입에는 대개 인덱스가 있다. 정리를 증명한다는 것은 내부적으로 이 절의 증명에서처럼 그런 타입의 식을 구성하는 일이다. 또 어떤 문제에는 인덱스를 갖는 데이터 타입이 꼭 알맞다. 언제 쓸지 판단하려면 먼저 능숙하게 쓸 줄 알아야 한다.



# 연습문제
%%%
tag := "dependent-type-pitfalls-exercises"
%%%

 * {anchorName plusR_succ_left}`plusR_succ_left`와 같은 방식의 재귀 함수를 써서 모든 {anchorName moreNames}`Nat` 값 {anchorName exercises}`n`과 {anchorName exercises}`k`에 대해 {anchorTerm exercises}`n.plusR k = n + k`임을 증명하라.
 * {anchorName moreNames}`Vect`에 대한 함수 중 {anchorName plusL}`plusL`보다 {anchorName plusR}`plusR`를 쓰는 편이 더 자연스럽고 {anchorName plusL}`plusL`를 쓰려면 정의에 증명을 넣어야 하는 예를 작성하라.
