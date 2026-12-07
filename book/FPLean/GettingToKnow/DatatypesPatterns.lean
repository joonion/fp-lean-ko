module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "데이터 타입과 패턴" =>
%%%
file := "Datatypes-and-Patterns"
tag := "datatypes-and-patterns"
%%%

구조체를 쓰면 서로 독립적인 여러 데이터를 하나로 묶고, 그 묶음을 새로운 타입으로 표현할 수 있다.
이렇게 여러 값을 함께 담는 타입을 *곱 타입*(product type)이라고 한다.
하지만 다루려는 개념을 구조체로는 자연스럽게 표현하기 어려운 경우도 많다.
예를 들어 문서 관리 프로그램에서 사용자를 권한에 따라 구별해야 한다고 하자. 문서 소유자도 있고, 문서를 편집할 수 있는 사용자도 있고, 읽기만 할 수 있는 사용자도 있다.
계산기에도 덧셈, 뺄셈, 곱셈처럼 피연산자 둘을 받는 여러 *이항 연산자*(binary operator)가 있다.
이처럼 여러 가지 중 하나를 고르는 상황은 구조체로 표현하기가 쉽지 않다.

또 구조체는 정해진 필드들을 관리하기에는 알맞지만, 많은 프로그램에는 원소의 개수를 미리 정할 수 없는 데이터가 필요하다.
트리나 리스트처럼 널리 쓰이는 자료구조는 대개 재귀적인 구조를 갖는다. 리스트에서 첫 원소를 제외하고 남은 부분도 리스트이고, 이진 트리의 왼쪽과 오른쪽 가지도 각각 이진 트리다.
앞서 예로 든 계산기에서는 식 자체의 구조가 재귀적이다. 가령 덧셈에서 더할 두 식이 각각 곱셈식일 수 있다.

여러 경우 가운데 하나를 선택할 수 있는 데이터 타입을 *합 타입*(sum type), 같은 타입의 값을 내부에 담을 수 있는 데이터 타입을 *재귀적 데이터 타입*(recursive datatype)이라고 한다.
재귀적 합 타입을 *귀납적 데이터 타입*(inductive datatype)이라고 하는데, 이런 타입의 값에 관한 명제를 수학적 귀납법으로 증명할 수 있기 때문이다.
프로그램에서는 패턴 매칭과 재귀 함수로 귀납적 데이터 타입의 값을 처리한다.

:::paragraph
내장 타입 중 상당수는 사실 표준 라이브러리에서 정의한 귀납적 데이터 타입이다.
예를 들어 {anchorName Bool}`Bool`은 다음과 같은 귀납적 데이터 타입이다.

```anchor Bool
inductive Bool where
  | false : Bool
  | true : Bool
```

이 정의는 크게 두 부분으로 나뉜다.
첫 줄에는 새 타입의 이름({anchorName Bool}`Bool`)을 적고, 나머지 줄에는 생성자를 하나씩 적는다.
구조체 생성자와 마찬가지로 귀납적 데이터 타입의 생성자도 데이터를 받아 그대로 담는 역할만 한다. 여기에 임의의 초기화 코드나 유효성 검사 코드를 넣을 수는 없다.
구조체와 달리 귀납적 데이터 타입에는 생성자를 여러 개 둘 수 있다.
여기에는 {anchorName Bool}`true`와 {anchorName Bool}`false`라는 두 생성자가 있고, 둘 다 인수를 받지 않는다.
구조체를 선언하면 그 타입과 이름이 같은 이름 공간에 관련 이름들이 생기듯, 귀납적 데이터 타입의 생성자도 해당 타입의 이름 공간에 속한다.
Lean 표준 라이브러리는 이 이름 공간에서 {anchorName BoolNames}`true`와 {anchorName BoolNames}`false`를 다시 내보낸다. 따라서 각각 {anchorName BoolNames}`Bool.true`와 {anchorName BoolNames}`Bool.false`라고 쓰지 않고 이름만 써도 된다.
:::

:::paragraph
데이터를 모델링할 때 다른 언어에서 봉인된 추상 클래스(sealed abstract class)를 쓸 만한 곳에 귀납적 데이터 타입을 쓰는 경우가 많다.
C#이나 Java 같은 언어에서는 {anchorName Bool}`Bool`에 해당하는 정의를 다음과 같이 쓸 수 있다.
```CSharp
abstract class Bool {}
class True : Bool {}
class False : Bool {}
```
하지만 구체적인 표현 방식에는 상당한 차이가 있다. 특히 추상 클래스가 아닌 클래스 하나하나는 새 타입인 동시에 새 데이터를 할당하는 방법을 제공한다.
위 객체 지향 예제에서 {CSharp}`True`와 {CSharp}`False`는 모두 {CSharp}`Bool`보다 구체적인 별개의 타입이지만, Lean의 정의로 새로 생기는 타입은 {anchorName Bool}`Bool` 하나다.
:::

음이 아닌 정수의 타입 {anchorName Nat}`Nat`도 귀납적 데이터 타입이다.

```anchor Nat
inductive Nat where
  | zero : Nat
  | succ (n : Nat) : Nat
```

여기서 {anchorName NatNames}`zero`는 0을, {anchorName NatNames}`succ`는 어떤 수의 후속자를 나타낸다.
{anchorName NatNames}`succ`의 선언에 나오는 {anchorName Nat}`Nat`은 지금 정의하고 있는 바로 그 타입 {anchorName Nat}`Nat`이다.
*후속자*(successor)는 ‘1만큼 더 큰 수’라는 뜻이다. 5의 후속자는 6이고, 32,185의 후속자는 32,186이다.
이 정의에 따르면 {anchorEvalStep four 1}`4`는 {anchorEvalStep four 0}`Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))`으로 표현한다.
이름만 조금 다를 뿐, 앞에서 본 {anchorName even}`Bool`의 정의와 거의 같다.
실질적인 차이는 {anchorName NatNames}`succ` 뒤에 {anchorTerm Nat}`(n : Nat)`가 붙었다는 점이다. 이는 생성자 {anchorName NatNames}`succ`가 {anchorName Nat}`Nat` 타입의 인수를 하나 받으며 그 이름이 {anchorName Nat}`n`이라는 뜻이다.
{anchorName NatNames}`zero`와 {anchorName NatNames}`succ`는 타입과 이름이 같은 이름 공간에 있으므로 각각 {anchorName NatNames}`Nat.zero`와 {anchorName NatNames}`Nat.succ`라고 써야 한다.

{anchorName Nat}`n` 같은 인수 이름은 Lean의 오류 메시지나 수학 증명을 작성할 때 받는 피드백에 나타날 수 있다.
Lean에서는 원한다면 이름을 지정해서 인수를 전달할 수도 있다.
그래도 보통 인수 이름은 구조체의 필드 이름보다 API에서 차지하는 비중이 작으므로 이름을 정하는 일도 그만큼 덜 중요하다.

C#이나 Java에서는 {CSharp}`Nat`을 다음처럼 정의할 수 있다.
```CSharp
abstract class Nat {}
class Zero : Nat {}
class Succ : Nat {
    public Nat n;
    public Succ(Nat pred) {
        n = pred;
    }
}
```
앞의 {anchorName Bool}`Bool` 예제처럼 이 정의로 Lean에서보다 많은 타입이 생긴다.
또한 이 예에서는 생성자 안에 실제로 실행할 초기화 코드가 있다. 이 점을 보면 Lean의 데이터 타입 생성자는 C#이나 Java의 생성자보다는 추상 클래스의 하위 클래스에 훨씬 가깝다는 것을 알 수 있다.

합 타입은 TypeScript에서 문자열 태그로 경우를 구별하는 유니온을 표현하는 방식과도 비슷하다.
TypeScript에서는 {typescript}`Nat`을 다음과 같이 정의할 수 있다.
```typescript
interface Zero {
    tag: "zero";
}

interface Succ {
    tag: "succ";
    predecessor: Nat;
}

type Nat = Zero | Succ;
```
{typescript}`Zero`와 {typescript}`Succ`가 각각 하나의 타입이므로 이 방식으로도 C#이나 Java에서처럼 Lean보다 많은 타입이 생긴다.
또 이 예를 보면 Lean의 생성자는 JavaScript나 TypeScript에서 어떤 내용을 담았는지 알려 주는 태그가 붙은 객체에 대응한다는 것을 알 수 있다.

# 패턴 매칭
%%%
tag := "pattern-matching"
%%%

많은 언어에서는 이런 데이터를 처리할 때 먼저 인스턴스의 소속을 검사하는 연산자로 어느 하위 클래스의 값을 받았는지 확인한 뒤, 해당 클래스의 필드 값을 읽는다.
클래스를 검사하면 어느 코드를 실행할지 정하면서 그 코드에 필요한 데이터가 있다는 점도 확인할 수 있다. 실제 데이터는 필드에서 꺼낸다.
Lean에서는 *패턴 매칭*(pattern matching)으로 이 두 가지 일을 한꺼번에 한다.

{anchorName isZero}`isZero`는 패턴 매칭을 쓰는 함수의 한 예다. 인수가 {anchorName isZero}`Nat.zero`이면 {anchorName isZero}`true`를, 그 밖에는 거짓을 반환한다.

```anchor isZero
def isZero (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => false
```

{kw}`match` 식은 함수의 인수 {anchorName isZero}`n`을 받아 어떤 구조로 이루어졌는지 살펴본다.
{anchorName isZero}`n`을 만든 생성자가 {anchorName isZero}`Nat.zero`이면 패턴 매칭의 첫 번째 분기로 들어가고 결과는 {anchorName isZero}`true`이다.
{anchorName isZero}`n`을 만든 생성자가 {anchorName isZero}`Nat.succ`이면 두 번째 분기로 들어가고 결과는 {anchorName isZero}`false`이다.

:::paragraph
{anchorEvalStep isZeroZeroSteps 0}`isZero Nat.zero`를 단계별로 평가하면 다음과 같다.

```anchorEvalSteps  isZeroZeroSteps
isZero Nat.zero
===>
match Nat.zero with
| Nat.zero => true
| Nat.succ k => false
===>
true
```
:::

:::paragraph
{anchorEvalStep isZeroFiveSteps 0}`isZero 5`도 비슷한 과정을 거쳐 평가된다.

```anchorEvalSteps  isZeroFiveSteps
isZero 5
===>
isZero (Nat.succ (Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))))
===>
match Nat.succ (Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))) with
| Nat.zero => true
| Nat.succ k => false
===>
false
```
:::

{anchorName isZero}`isZero`의 두 번째 분기에 쓰인 {anchorName isZero}`k`에는 역할이 있다.
{anchorName isZero}`Nat.succ`의 인수로 들어 있는 {anchorName isZero}`Nat` 값을 이 이름으로 꺼내 쓸 수 있다.
이렇게 얻은 더 작은 수로 식의 최종 결과를 계산할 수 있다.


:::paragraph
어떤 수 $`n`의 후속자가 $`n`보다 1만큼 큰 수(즉, $`n + 1`)이듯이, *전임자*(predecessor)는 그 수보다 1만큼 작은 수다.
{anchorName pred}`pred`가 {anchorName pred}`Nat` 값의 전임자를 구하는 함수라면 다음 예에서 각각 표시된 결과가 나와야 한다.

```anchor  predFive
#eval pred 5
```

```anchorInfo predFive
4
```

```anchor predBig
#eval pred 839
```

```anchorInfo predBig
838
```
:::

:::paragraph
{anchorName Nat}`Nat`은 음수를 표현할 수 없으므로 {anchorName NatNames}`Nat.zero`의 전임자는 무엇으로 해야 할지 난감하다.
보통 {anchorName Nat}`Nat`에서는 음수가 나올 연산의 결과를 {anchorName NatNames}`zero` 자체로 정한다.

```anchor predZero
#eval pred 0
```
```anchorInfo predZero
0
```
:::


{anchorName pred}`Nat` 값의 전임자를 구하려면 먼저 그 값을 어떤 생성자로 만들었는지 확인한다.
{anchorName pred}`Nat.zero`로 만들었다면 결과는 {anchorName pred}`Nat.zero`다.
{anchorName pred}`Nat.succ`로 만들었다면 그 안에 들어 있는 {anchorName plus}`Nat` 값에 {anchorName pred}`k`라는 이름을 붙인다.
이 {anchorName pred}`Nat` 값이 바로 구하려는 전임자이므로 {anchorName pred}`Nat.succ` 분기의 결과는 {anchorName pred}`k`다.

```anchor pred
def pred (n : Nat) : Nat :=
  match n with
  | Nat.zero => Nat.zero
  | Nat.succ k => k
```

:::paragraph
이 함수를 {anchorTerm predFiveSteps}`5`에 적용하면 다음 단계를 거친다.

```anchorEvalSteps  predFiveSteps
pred 5
===>
pred (Nat.succ 4)
===>
match Nat.succ 4 with
| Nat.zero => Nat.zero
| Nat.succ k => k
===>
4
```
:::

:::paragraph
패턴 매칭은 합 타입뿐 아니라 구조체에도 쓸 수 있다.
예를 들어 {anchorName depth}`Point3D`에서 세 번째 좌표를 꺼내는 함수는 다음처럼 작성할 수 있다.

```anchor depth
def depth (p : Point3D) : Float :=
  match p with
  | { x:= h, y := w, z := d } => d
```

여기서는 {anchorName fragments}`Point3D.z` 접근 함수를 쓰는 편이 훨씬 간단하지만, 때로는 구조체 패턴을 쓰는 것이 함수를 작성하는 가장 간단한 방법이다.
:::

# 재귀 함수
%%%
tag := "recursive-functions"
%%%

정의하는 도중에 자기 자신의 이름을 참조하는 정의를 *재귀적 정의*(recursive definition)라고 한다.
귀납적 데이터 타입은 재귀적으로 정의할 수 있다. 실제로 {anchorName Nat}`Nat`이 그런 예다. 그 생성자 {anchorName Nat}`succ`는 또 다른 {anchorName Nat}`Nat` 값을 인수로 받는다.
재귀적 데이터 타입으로는 가용 메모리 같은 기술적 제약이 허용하는 한 얼마든지 큰 데이터를 표현할 수 있다.
데이터 타입을 정의할 때 모든 자연수에 대해 생성자를 하나씩 적을 수 없듯이, 가능한 모든 값에 대해 패턴 매칭 분기를 하나씩 적을 수도 없다.

:::paragraph
재귀적 데이터 타입을 다룰 때는 재귀 함수가 잘 어울린다.
{anchorName even}`Nat`을 다루는 간단한 재귀 함수로 인수가 짝수인지 검사해 보자.
먼저 {anchorName even}`Nat.zero`는 짝수다.
이처럼 재귀 호출을 하지 않는 분기를 *기저 사례*(base case)라고 한다.
홀수의 후속자는 짝수이고 짝수의 후속자는 홀수다.
따라서 {anchorName even}`Nat.succ`로 만든 수가 짝수일 필요충분조건은 생성자의 인수가 짝수가 아니라는 것이다.

```anchor even
def even (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (even k)
```

:::


{anchorName even}`Nat`에 대한 재귀 함수를 작성할 때는 흔히 이런 식으로 생각한다.
먼저 {anchorName even}`Nat.zero`일 때 무엇을 할지 정한다.
그런 다음 임의의 {anchorName even}`Nat` 값에 대한 결과로 그 값의 후속자에 대한 결과를 구하는 방법을 정하고, *재귀 호출*(recursive call)의 결과에 그 방법을 적용한다.
이 방식을 *구조적 재귀*(structural recursion)라고 한다.

:::paragraph
다른 많은 언어와 달리 Lean은 기본적으로 모든 재귀 함수가 언젠가는 기저 사례에 도달하도록 보장한다.
프로그래밍 관점에서 보면 실수로 무한 루프를 만드는 일을 막을 수 있다.
특히 정리를 증명할 때 무한 루프는 심각한 문제를 일으키므로 이런 보장이 중요하다.
따라서 다음처럼 처음 받은 수를 그대로 넘겨 자신을 재귀적으로 호출하는 {anchorName even}`even`의 변형을 Lean은 받아들이지 않는다.

```anchor evenLoops
def evenLoops (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (evenLoops n)
```
이 메시지에서 눈여겨볼 점은 Lean이 이 재귀 함수가 항상 기저 사례에 도달한다고 판단할 수 없었다는 것이다. 실제로도 이 함수는 항상 기저 사례에 도달하지는 않는다.

```anchorError evenLoops
fail to show termination for
  evenLoops
with errors
failed to infer structural recursion:
Not considering parameter n of evenLoops:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `evenLoops` does not take any (non-fixed) arguments
```

:::

:::paragraph
덧셈은 인수를 두 개 받지만 어느 생성자로 만들었는지 살펴볼 인수는 하나면 된다.
어떤 수 $`n`에 0을 더한 결과는 $`n` 그대로다.
$`n`에 $`k`의 후속자를 더하려면, 먼저 $`n`에 $`k`를 더하고 그 결과의 후속자를 구한다.

```anchor plus
def plus (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => n
  | Nat.succ k' => Nat.succ (plus n k')
```

:::

:::paragraph
{anchorName plus}`plus`의 정의에서 {anchorName plus}`k'`라는 이름은 인수 {anchorName plus}`k`와 관련이 있으면서도 서로 다른 값임을 드러내려고 골랐다.
예를 들어 {anchorEvalStep plusThreeTwo 0}`plus 3 2`을 평가하는 과정을 따라가 보자.

```anchorEvalSteps  plusThreeTwo
plus 3 2
===>
plus 3 (Nat.succ (Nat.succ Nat.zero))
===>
match Nat.succ (Nat.succ Nat.zero) with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k')
===>
Nat.succ (plus 3 (Nat.succ Nat.zero))
===>
Nat.succ (match Nat.succ Nat.zero with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k'))
===>
Nat.succ (Nat.succ (plus 3 Nat.zero))
===>
Nat.succ (Nat.succ (match Nat.zero with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k')))
===>
Nat.succ (Nat.succ 3)
===>
5
```
:::

:::paragraph
덧셈 $`n + k`은 $`n`에 {anchorName times}`Nat.succ`를 $`k`번 적용하는 연산으로 볼 수 있다.
마찬가지로 곱셈 $`n × k`는 $`n`을 $`k`번 거듭 더하는 연산이고, 뺄셈 $`n - k`는 $`n`에서 시작해 전임자를 $`k`번 구하는 연산이다.

```anchor times
def times (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => Nat.zero
  | Nat.succ k' => plus n (times n k')
```

```anchor minus
def minus (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => n
  | Nat.succ k' => pred (minus n k')
```

:::

:::paragraph
모든 함수를 구조적 재귀로 쉽게 작성할 수 있는 것은 아니다.
덧셈을 {anchorName plus}`Nat.succ`의 반복, 곱셈을 덧셈의 반복, 뺄셈을 전임자 구하기의 반복으로 보았다면 나눗셈도 뺄셈을 반복해서 구현할 수 있을 듯하다.
이때 나누어지는 수가 나누는 수보다 작으면 결과는 0이다.
그렇지 않으면 나누어지는 수에서 나누는 수를 뺀 뒤, 그 차를 다시 나누는 수로 나눈 결과의 후속자가 답이다.

```anchor div
def div (n : Nat) (k : Nat) : Nat :=
  if n < k then
    0
  else Nat.succ (div (n - k) k)
```
:::

:::paragraph
두 번째 인수가 {anchorTerm div}`0`이 아니면 매번 기저 사례에 가까워지므로 이 프로그램은 종료한다.
하지만 구조적 재귀는 아니다. 0에 대한 결과를 정하고 더 작은 {anchorName div}`Nat` 값에 대한 결과로 그 후속자에 대한 결과를 구하는 방식을 따르지 않기 때문이다.
특히 재귀 호출에 넘기는 것은 입력을 만든 생성자의 인수가 아니라, 다른 함수를 호출해서 얻은 값이다.
그래서 Lean은 다음 메시지와 함께 정의를 거부한다.

```anchorError div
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

이 메시지는 {anchorName div}`div`가 종료한다는 증명을 직접 작성해야 한다는 뜻이다. 이 주제는 {ref "division-as-iterated-subtraction"}[마지막 장]에서 다룬다.
:::
