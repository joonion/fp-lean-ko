module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "다형성" =>
%%%
tag := "polymorphism"
file := "Polymorphism"
%%%

대다수 언어에서처럼 Lean에서도 타입이 인수를 받을 수 있다.
예를 들어 {anchorTerm fragments}`List Nat`은 자연수의 리스트, {anchorTerm fragments}`List String`은 문자열의 리스트, {anchorTerm fragments}`List (List Point)`는 점의 리스트를 원소로 갖는 리스트의 타입이다.
C#이나 Java 같은 언어에서 {CSharp}`List<Nat>`, {CSharp}`List<String>`, {CSharp}`List<List<Point>>`라고 쓰는 것과 비슷하다.
Lean에서는 함수에 인수를 전달할 때처럼 타입에 인수를 전달할 때도 공백으로 구분한다.

함수형 프로그래밍에서 *다형성*(polymorphism)은 보통 데이터 타입이나 정의가 타입을 인수로 받는 성질을 가리킨다.
객체 지향 프로그래밍에서는 같은 용어를 보통 하위 클래스가 상위 클래스의 동작 일부를 재정의할 수 있다는 뜻으로 쓴다.
이 책에서 ‘다형성’은 항상 첫 번째 뜻으로 쓴다.
데이터 타입이나 정의 안에서는 *타입 매개변수*(type parameter)의 이름을 쓸 수 있다. 그 자리에 어떤 타입을 *타입 인수*(type argument)로 넣느냐에 따라 같은 데이터 타입이나 정의를 여러 타입에 걸쳐 쓸 수 있다.

:::paragraph
{anchorName Point}`Point` 구조체에서는 {anchorName Point}`x`와 {anchorName Point}`y` 필드가 모두 {anchorName Point}`Float` 값이어야 한다.
하지만 점의 각 좌표를 꼭 특정한 방식으로 표현해야 할 이유는 없다.
{anchorName Point}`Point`를 다형적으로 정의한 {anchorName PPoint}`PPoint`는 타입 하나를 인수로 받아 두 필드에 모두 쓸 수 있다.

```anchor PPoint
structure PPoint (α : Type) where
  x : α
  y : α
```

:::

함수 정의에서 함수 이름 바로 뒤에 매개변수를 쓰듯이, 구조체를 정의할 때도 구조체 이름 바로 뒤에 매개변수를 쓴다.
Lean에서는 더 구체적인 이름이 떠오르지 않으면 관례적으로 타입 매개변수의 이름에 그리스 문자를 쓴다.
{anchorTerm PPoint}`Type`은 다른 타입을 나타내는 타입이다. 예를 들어 {anchorName Nat}`Nat`, {anchorTerm fragments}`List String`, {anchorTerm fragments}`PPoint Int`의 타입은 모두 {anchorTerm PPoint}`Type`이다.

:::paragraph
{anchorName PPoint}`PPoint`도 {anchorName fragments}`List`처럼 구체적인 타입을 인수로 전달해서 쓸 수 있다.

```anchor natPoint
def natOrigin : PPoint Nat :=
  { x := Nat.zero, y := Nat.zero }
```

이 예에서는 두 필드의 값이 모두 {anchorName natPoint}`Nat`이어야 한다.
함수 호출에서 매개변수를 실제 인수 값으로 바꾸듯이, {anchorName PPoint}`PPoint`에 {anchorName fragments}`Nat`을 인수로 전달하면 {anchorName PPoint}`x`와 {anchorName PPoint}`y`의 타입이 {anchorName fragments}`Nat`인 구조체를 얻는다. 매개변수 이름 {anchorName PPoint}`α`를 실제 타입 인수 {anchorName fragments}`Nat`으로 바꾸었기 때문이다.
Lean에서 타입은 일반적인 식이므로 {anchorName PPoint}`PPoint` 같은 다형적 타입에 인수를 전달할 때도 특별한 구문이 필요하지 않다.
:::

:::paragraph
정의도 타입을 인수로 받아 다형성을 가질 수 있다.
함수 {anchorName replaceX}`replaceX`는 {anchorName replaceX}`PPoint`의 {anchorName replaceX}`x` 필드를 새 값으로 바꾼다.
{anchorName replaceX}`replaceX`가 _어떤_ 좌표 타입의 점에나 동작하려면 함수 자체도 다형적이어야 한다.
그러려면 첫 번째 인수로 좌표의 타입을 받고, 뒤에 오는 매개변수의 타입에서 이 첫 번째 매개변수의 이름을 참조하면 된다.

```anchor replaceX
def replaceX (α : Type) (point : PPoint α) (newX : α) : PPoint α :=
  { point with x := newX }
```

다시 말해 {anchorName replaceX}`point`와 {anchorName replaceX}`newX`의 타입에 나오는 {anchorName replaceX}`α`는 _첫 번째 인수로 전달한 바로 그 타입_을 가리킨다.
함수 본문에서 매개변수 이름이 실제로 전달한 값을 가리키는 것과 비슷하다.
:::

:::paragraph

Lean에서 {anchorName replaceX}`replaceX`의 타입을 확인한 뒤 {anchorTerm replaceXNatOriginFiveT}`replaceX Nat`의 타입을 확인해 보면 이 점이 드러난다.

```anchorTerm replaceXT
#check (replaceX)
```

```anchorInfo replaceXT
replaceX : (α : Type) → PPoint α → α → PPoint α
```

이 함수 타입에는 첫 번째 매개변수의 _이름_이 들어 있고, 뒤에 오는 인수들의 타입은 이 이름을 참조한다.
함수를 적용한 식의 값을 구할 때는 본문에 나오는 매개변수 이름에 인수 값을 *대입*(substitution)한다. 마찬가지로 함수 적용의 타입을 구할 때는 반환 타입에 나오는 매개변수 이름에 그 값을 대입한다.
첫 번째 인수로 {anchorName replaceXNatT}`Nat`을 전달하면 타입의 나머지 부분에 나오는 모든 {anchorName replaceX}`α`가 {anchorName replaceXNatT}`Nat`으로 바뀐다.

```anchorTerm replaceXNatT
#check replaceX Nat
```

```anchorInfo replaceXNatT
replaceX Nat : PPoint Nat → Nat → PPoint Nat
```

나머지 인수는 타입에 이름이 명시되어 있지 않으므로 인수를 더 전달해도 이런 대입은 더 일어나지 않는다.

```anchorTerm replaceXNatOriginT
#check replaceX Nat natOrigin
```

```anchorInfo replaceXNatOriginT
replaceX Nat natOrigin : Nat → PPoint Nat
```

```anchorTerm replaceXNatOriginFiveT
#check replaceX Nat natOrigin 5
```

```anchorInfo replaceXNatOriginFiveT
replaceX Nat natOrigin 5 : PPoint Nat
```

:::

:::paragraph
타입을 인수로 전달해 함수 적용식 전체의 타입을 정했어도, 그 식은 그대로 평가할 수 있다.

```anchorTerm replaceXNatOriginFiveV
#eval replaceX Nat natOrigin 5
```

```anchorInfo replaceXNatOriginFiveV
{ x := 5, y := 0 }
```

:::

:::paragraph
다형적 함수는 이름을 붙인 타입 인수를 받고, 뒤에 오는 타입에서 그 이름을 참조한다.
그렇다고 타입 인수에만 이름을 붙일 수 있는 것은 아니다.
예를 들어 양수와 음수의 부호를 나타내는 다음 데이터 타입을 보자.

```anchor Sign
inductive Sign where
  | pos
  | neg
```

:::

:::paragraph
이 부호를 인수로 받는 함수를 작성할 수 있다. 부호가 양이면 {anchorName posOrNegThree}`Nat`을 반환하고 음이면 {anchorName posOrNegThree}`Int`를 반환한다.

```anchor posOrNegThree
def posOrNegThree (s : Sign) :
    match s with | Sign.pos => Nat | Sign.neg => Int :=
  match s with
  | Sign.pos => (3 : Nat)
  | Sign.neg => (-3 : Int)
```

타입도 일급 값이고 Lean의 일반적인 계산 규칙을 따르므로 데이터 타입의 값에 패턴 매칭해서 타입을 계산할 수 있다.
Lean은 이 함수를 검사할 때 본문의 {kw}`match` 식과 타입의 {kw}`match` 식이 서로 대응한다는 점을 이용한다. 따라서 {anchorName Sign}`pos` 분기의 기대 타입은 {anchorName posOrNegThree}`Nat`이 되고 {anchorName Sign}`neg` 분기의 기대 타입은 {anchorName posOrNegThree}`Int`가 된다.

:::

:::paragraph
{anchorName posOrNegThree}`posOrNegThree`를 {anchorName Sign}`pos`에 적용하면 함수 본문과 반환 타입 양쪽에서 매개변수 이름 {anchorName posOrNegThree}`s`가 {anchorName Sign}`pos`로 바뀐다.
식 자체도, 그 식의 타입도 평가할 수 있다.

```anchorEvalSteps posOrNegThreePos
(posOrNegThree Sign.pos :
 match Sign.pos with | Sign.pos => Nat | Sign.neg => Int)
===>
((match Sign.pos with
  | Sign.pos => (3 : Nat)
  | Sign.neg => (-3 : Int)) :
 match Sign.pos with | Sign.pos => Nat | Sign.neg => Int)
===>
((3 : Nat) : Nat)
===>
3
```

:::

# 연결 리스트
%%%
tag := "linked-lists"
%%%

:::paragraph
Lean의 표준 라이브러리는 기본 *연결 리스트*(linked list) 타입 {anchorName fragments}`List`과, 리스트를 편리하게 쓸 수 있는 전용 구문을 제공한다.
리스트를 적을 때는 대괄호를 쓴다.
예를 들어 10보다 작은 소수의 리스트는 다음처럼 적는다.

```anchor primesUnder10
def primesUnder10 : List Nat := [2, 3, 5, 7]
```

:::

:::paragraph
내부적으로 {anchorName List}`List`는 다음과 같이 정의한 귀납적 데이터 타입이다.

```anchor List
inductive List (α : Type) where
  | nil : List α
  | cons : α → List α → List α
```

표준 라이브러리의 실제 정의에는 아직 소개하지 않은 기능도 들어 있어 조금 다르지만, 핵심은 같다.
{anchorName List}`List`는 {anchorName PPoint}`PPoint`처럼 타입 하나를 인수로 받는다. 바로 리스트에 담을 원소의 타입이다.
생성자를 보면 {anchorTerm List}`List α` 값은 {anchorName List}`nil`이나 {anchorName List}`cons`로 만들 수 있다.
{anchorName List}`nil`은 빈 리스트를 나타내고 {anchorName List}`cons`는 비어 있지 않은 리스트를 만든다.
{anchorName List}`cons`의 첫 번째 인수는 리스트의 머리, 두 번째 인수는 꼬리다.
원소가 $`n`개인 리스트에는 {anchorName List}`cons` 생성자가 $`n`개 있고 마지막 생성자의 꼬리는 {anchorName List}`nil`이다.

:::

:::paragraph
{anchorName primesUnder10}`primesUnder10` 예제를 {anchorName List}`List`의 생성자로 직접 쓰면 구조가 더 잘 드러난다.

```anchor explicitPrimesUnder10
def explicitPrimesUnder10 : List Nat :=
  List.cons 2 (List.cons 3 (List.cons 5 (List.cons 7 List.nil)))
```

두 정의는 완전히 동등하지만 {anchorName explicitPrimesUnder10}`explicitPrimesUnder10`보다 {anchorName primesUnder10}`primesUnder10`이 훨씬 읽기 쉽다.
:::

:::paragraph
{anchorName List}`List`를 처리하는 함수는 {anchorName Nat}`Nat`을 처리하는 함수와 거의 같은 방식으로 정의할 수 있다.
연결 리스트를 {anchorName Nat}`Nat`에 빗대어 보면, {anchorName Nat}`succ` 생성자마다 데이터를 담는 필드를 하나씩 덧붙인 셈이다.
이렇게 보면 리스트의 길이를 구하는 일은 각 {anchorName List}`cons`를 {anchorName Nat}`succ`로, 마지막 {anchorName List}`nil`을 {anchorName Nat}`zero`로 바꾸는 과정이다.
{anchorName replaceX}`replaceX`가 점의 좌표 타입을 인수로 받았듯이 {anchorName length1EvalSummary}`length`는 리스트 원소의 타입을 인수로 받는다.
문자열 리스트라면 첫 번째 인수가 {anchorName length1EvalSummary}`String`이다. 예를 들어 {anchorEvalStep length1EvalSummary 0}`length String ["Sourdough", "bread"]`처럼 쓴다.
다음과 같이 계산되어야 한다.

```anchorEvalSteps length1EvalSummary
length String ["Sourdough", "bread"]
===>
length String (List.cons "Sourdough" (List.cons "bread" List.nil))
===>
Nat.succ (length String (List.cons "bread" List.nil))
===>
Nat.succ (Nat.succ (length String List.nil))
===>
Nat.succ (Nat.succ Nat.zero)
===>
2
```

:::

:::paragraph

{anchorName length1}`length`의 정의는 리스트 원소의 타입을 인수로 받으므로 다형적이고, 자기 자신을 참조하므로 재귀적이다.
대체로 함수의 모양은 데이터의 모양을 따른다. 데이터 타입이 재귀적이면 함수도 재귀적인 경우가 많고, 데이터 타입이 다형적이면 함수도 다형적인 경우가 많다.

```anchor length1
def length (α : Type) (xs : List α) : Nat :=
  match xs with
  | List.nil => Nat.zero
  | List.cons y ys => Nat.succ (length α ys)
```

:::

아직 값을 모르는 리스트를 가리킬 때는 관례적으로 {lit}`xs`나 {lit}`ys` 같은 이름을 쓴다.
끝의 {lit}`s`는 복수를 나타낸다. 영어로 읽을 때도 두 글자를 따로 ‘엑스 에스’, ‘와이 에스’라고 읽지 않고 복수형 ‘엑시즈’, ‘와이즈’로 읽는다.

:::paragraph
리스트를 다루는 함수를 더 읽기 쉽게 쓰려면 패턴에서도 {anchorName List}`nil` 대신 대괄호 표기 {anchorTerm length2}`[]`를, {anchorName List}`cons` 대신 중위 연산자 {anchorTerm length2}`::`를 쓸 수 있다.

```anchor length2
def length (α : Type) (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length α ys)
```

:::

# 암시적 인수
%%%
tag := "implicit-parameters"
%%%

:::paragraph
{anchorName replaceX}`replaceX`와 {anchorName length1}`length`를 호출할 때는 다소 번거로운 점이 있다. 뒤에 오는 값만으로도 보통 타입 인수가 하나로 정해지는데 매번 적어 주어야 한다.
실제로 대다수 언어의 컴파일러는 타입 인수를 스스로 알아내며 가끔만 사용자의 도움을 필요로 한다.
Lean도 마찬가지다.
함수를 정의할 때 매개변수를 소괄호 대신 중괄호로 감싸면 *암시적 인수*(implicit argument)로 전달하도록 선언할 수 있다.
예를 들어 {anchorName replaceXImp}`replaceX`의 타입 인수를 암시적으로 받으려면 다음과 같이 쓴다.

```anchor replaceXImp
def replaceX {α : Type} (point : PPoint α) (newX : α) : PPoint α :=
  { point with x := newX }
```

이제 {anchorName replaceXImpNat}`natOrigin`에 이 함수를 적용할 때 {anchorName NatDoubleFour}`Nat`을 명시하지 않아도 된다. Lean이 뒤에 오는 인수에서 {anchorName replaceXImp}`α`의 값을 _추론_할 수 있기 때문이다.

```anchor replaceXImpNat
#eval replaceX natOrigin 5
```

```anchorInfo replaceXImpNat
{ x := 5, y := 0 }
```

:::

:::paragraph

마찬가지로 {anchorName lengthImp}`length`도 원소의 타입을 암시적으로 받도록 다시 정의할 수 있다.

```anchor lengthImp
def length {α : Type} (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

이제 {anchorName lengthImp}`length`를 {anchorName lengthImpPrimes}`primesUnder10`에 곧바로 적용할 수 있다.

```anchor lengthImpPrimes
#eval length primesUnder10
```

```anchorInfo lengthImpPrimes
4
```

:::

:::paragraph
Lean 표준 라이브러리에서 이 함수의 이름은 {anchorName lengthExpNat}`List.length`다. 따라서 구조체 필드에 접근할 때 쓰는 점 표기법으로 리스트의 길이도 구할 수 있다.

```anchor lengthDotPrimes
#eval primesUnder10.length
```

```anchorInfo lengthDotPrimes
4
```

:::

:::paragraph
C#이나 Java에서도 가끔 타입 인수를 명시해야 하듯이 Lean도 암시적 인수를 항상 알아내지는 못한다.
이럴 때는 이름을 지정해서 인수를 전달할 수 있다.
예를 들어 {anchorName lengthExpNat}`List.length`를 정수 리스트에만 쓰도록 하려면 {anchorTerm lengthExpNat}`α`를 {anchorName lengthExpNat}`Int`로 지정한다.

```anchor lengthExpNat
#check List.length (α := Int)
```

```anchorInfo lengthExpNat
List.length : List Int → Nat
```

:::

# 그 밖의 내장 데이터 타입
%%%
tag := "more-built-in-types"
%%%

Lean의 표준 라이브러리에는 리스트 외에도 다양한 상황에 활용할 수 있는 구조체와 귀납적 데이터 타입이 여럿 있다.

## {lit}`Option`
%%%
tag := "Option"
%%%
모든 리스트에 첫 번째 원소가 있는 것은 아니다. 빈 리스트도 있다.
컬렉션을 다루는 연산은 원하는 대상을 찾지 못할 때가 많다.
예를 들어 리스트의 첫 번째 원소를 찾는 함수에서 그런 원소가 없을 수 있다. 따라서 첫 번째 원소가 없었다는 사실을 알릴 방법이 필요하다.

많은 언어에서는 값이 없음을 나타내는 값으로 {CSharp}`null`을 쓴다.
Lean에서는 기존 타입에 특별한 {CSharp}`null` 값을 추가하는 대신, 값의 부재를 나타내는 표시를 다른 타입에 덧붙일 수 있도록 {anchorName Option}`Option`이라는 데이터 타입을 제공한다.
예를 들어 널을 허용하는 {anchorName fragments}`Int`는 {anchorTerm nullOne}`Option Int`로, 널을 허용하는 문자열 리스트는 {anchorTerm fragments}`Option (List String)`으로 표현한다.
널 허용 여부를 별도 타입으로 표현하면 프로그래머가 {CSharp}`null` 검사를 빠뜨리는 일을 타입 체계가 막아 준다. {anchorName nullOne}`Int`가 필요한 자리에 {anchorTerm nullOne}`Option Int`를 쓸 수 없기 때문이다.

:::paragraph
{anchorName Option}`Option`에는 {anchorName Option}`some`과 {anchorName Option}`none`이라는 두 생성자가 있다. 각각 기저 타입의 값이 있는 경우와 없는 경우를 나타낸다.
값이 있음을 나타내는 생성자 {anchorName Option}`some`은 그 값을 담고, {anchorName Option}`none`은 인수를 받지 않는다.

```anchor Option
inductive Option (α : Type) : Type where
  | none : Option α
  | some (val : α) : Option α
```

:::

{anchorName Option}`Option`은 C#이나 Kotlin의 *널 허용 타입*(nullable type)과 무척 비슷하지만 차이도 있다.
이런 언어에서 어떤 타입(예를 들어 {CSharp}`Boolean`)이 항상 실제 값({CSharp}`true` 또는 {CSharp}`false`)을 가리킨다면, {CSharp}`Boolean?`나 {CSharp}`Nullable<Boolean>`는 여기에 더해 {CSharp}`null` 값도 허용한다.
타입 체계에서 이 차이를 추적하면 유용하다. 타입 검사기와 도구들이 {CSharp}`null` 검사를 잊지 않도록 도와주고, 타입 시그니처에서 널 허용 여부를 명시한 API는 사용자에게 더 많은 정보를 준다.
하지만 이 언어들의 널 허용 타입은 값이 없을 가능성을 여러 겹으로 구별할 수 없다는 점에서 Lean의 {anchorName Option}`Option`과 크게 다르다.
{anchorTerm nullThree}`Option (Option Int)`의 값은 {anchorTerm nullOne}`none`, {anchorTerm nullTwo}`some none`, {anchorTerm nullThree}`some (some 360)`처럼 만들 수 있다.
반면 Kotlin에서는 {Kotlin}`T??`와 {Kotlin}`T?`를 동등하게 취급한다.
실무에서는 이런 미묘한 차이가 드물게나마 중요할 때가 있다.

:::paragraph
리스트의 첫 번째 원소가 있을 때 그 원소를 얻으려면 {anchorName headHuh}`List.head?`를 쓴다.
물음표는 이름의 일부다. C#이나 Kotlin에서 널 허용 타입을 표시하는 물음표와는 별개다.
{anchorName headHuh}`List.head?`의 정의에서는 리스트의 꼬리를 밑줄로 나타낸다.
패턴에서 밑줄은 어떤 값과도 일치하지만 그 값을 가리킬 변수를 도입하지 않는다.
이름 대신 밑줄을 쓰면 입력의 그 부분을 쓰지 않는다는 뜻이 독자에게 분명해진다.

```anchor headHuh
def List.head? {α : Type} (xs : List α) : Option α :=
  match xs with
  | [] => none
  | y :: _ => some y
```

:::

Lean에서는 실패할 수 있는 연산을 여러 버전으로 정의하고 접미사로 구별하는 관례가 있다. {anchorName Option}`Option`을 반환하는 버전에는 {lit}`?`를, 잘못된 입력을 받으면 프로그램이 중단되는 버전에는 {lit}`!`를, 실패하는 경우 기본값을 반환하는 버전에는 {lit}`D`를 붙인다.
이 관례에 따라 {anchorName fragments}`List.head`는 호출할 때 리스트가 비어 있지 않다는 수학적 근거를 요구하고, {anchorName fragments}`List.head?`는 {anchorName Option}`Option`을 반환한다. {anchorName fragments}`List.head!`는 빈 리스트를 받으면 프로그램을 중단시키고, {anchorName fragments}`List.headD`는 빈 리스트일 때 반환할 기본값을 인수로 받는다.
Lean은 많은 언어보다 이름에 허용하는 문자가 다양하다. 물음표와 느낌표도 특별한 구문이 아니라 이름의 일부다.

:::paragraph

{anchorName fragments}`head?`는 {lit}`List` 이름 공간에 정의되어 있으므로 점 표기법으로 쓸 수 있다.

```anchor headSome
#eval primesUnder10.head?
```

```anchorInfo headSome
some 2
```

그런데 빈 리스트로 테스트하면 오류가 두 개 나온다.

```anchor headNoneBad
#eval [].head?
```

```anchorError headNoneBad
don't know how to synthesize implicit argument `α`
  @List.nil ?m.3
context:
⊢ Type ?u.71462
```

```anchorError headNoneBad
don't know how to synthesize implicit argument `α`
  @_root_.List.head? ?m.3 []
context:
⊢ Type ?u.71462
```

:::

:::paragraph
Lean이 식의 타입을 완전히 결정하지 못했기 때문이다.
구체적으로 {anchorName fragments}`List.head?`와 {anchorName fragments}`List.nil`의 암시적 타입 인수를 어느 쪽도 알아낼 수 없었다.
Lean 출력에서 {lit}`?m.XYZ`는 추론하지 못한 프로그램의 한 부분을 나타낸다.
이처럼 아직 결정하지 못한 부분을 *메타변수*(metavariable)라고 하며, 일부 오류 메시지에서 볼 수 있다.
식을 평가하려면 Lean이 타입을 알아낼 수 있어야 한다. 빈 리스트에는 타입의 단서가 될 원소가 하나도 없다.
타입을 명시적으로 전달하면 Lean이 계산을 진행할 수 있다.

```anchor headNone
#eval [].head? (α := Int)
```

```anchorInfo headNone
none
```

타입 명시를 써도 된다.

```anchor headNoneTwo
#eval ([] : List Int).head?
```

```anchorInfo headNoneTwo
none
```

두 오류 메시지에는 눈여겨볼 단서가 있다.
두 메시지에 빠진 암시적 인수가 _같은_ 메타변수로 표시된다. Lean이 실제 값은 알아내지 못했지만, 두 자리에 들어갈 값이 같아야 한다는 점은 알아냈다는 뜻이다.

:::

## {lit}`Prod`
%%%
tag := "prod"
%%%

‘곱’(product)을 줄인 이름인 {anchorName Prod}`Prod`는 두 값을 하나로 묶는 범용 구조체다.
예를 들어 {anchorTerm fragments}`Prod Nat String`은 {anchorName fragments}`Nat` 하나와 {anchorName fragments}`String` 하나를 담는다.
따라서 {anchorTerm natPoint}`PPoint Nat` 자리에 {anchorTerm fragments}`Prod Nat Nat`를 써도 두 자연수를 묶어 표현할 수 있다.
{anchorName fragments}`Prod`는 C#의 튜플, Kotlin의 {Kotlin}`Pair` 및 {Kotlin}`Triple` 타입, C++의 {cpp}`tuple`과 무척 비슷하다.
많은 프로그램에서는 {anchorName Point}`Point`처럼 간단한 경우에도 직접 구조체를 정의하는 편이 좋다. 문제에서 쓰는 용어로 이름을 지으면 코드가 읽기 쉬워지기 때문이다.
또 서로 다른 개념에 서로 다른 타입을 부여하면 둘을 혼동하는 일도 막을 수 있어 더 많은 오류를 잡아낸다.

반면 새 타입을 정의할 만큼 이득이 크지 않은 경우도 있다.
또 어떤 라이브러리는 범용성이 높아 ‘쌍’보다 더 구체적인 개념을 붙이기 어렵다.
표준 라이브러리에서 내장 쌍 타입을 다루기 쉽게 해 주는 편의 함수를 다양하게 제공한다는 점도 고려할 만하다.

:::paragraph
구조체 {anchorName Prod}`Prod`는 타입 인수 두 개를 받도록 정의한다.

```anchor Prod
structure Prod (α : Type) (β : Type) : Type where
  fst : α
  snd : β
```

:::

:::paragraph
리스트는 워낙 자주 쓰이므로 읽기 편하도록 전용 구문을 제공한다.
같은 이유로 곱 타입과 그 생성자에도 전용 구문이 있다.
타입 {anchorTerm ProdSugar}`Prod α β`는 보통 집합의 데카르트 곱 표기를 본떠 {anchorTerm ProdSugar}`α × β`라고 쓴다.
{anchorName ProdSugar}`Prod`의 값에도 수학에서 흔히 쓰는 쌍 표기법을 쓸 수 있다.
다시 말해 다음처럼 쓰는 대신

```anchor fivesStruct
def fives : String × Int := { fst := "five", snd := 5 }
```

이렇게만 적어도 된다.

```anchor fives
def fives : String × Int := ("five", 5)
```

:::

:::paragraph

두 표기 모두 오른쪽부터 묶는다. 따라서 다음 정의들은 서로 동등하다.

```anchor sevens
def sevens : String × Int × Nat := ("VII", 7, 4 + 3)
```

```anchor sevensNested
def sevens : String × (Int × Nat) := ("VII", (7, 4 + 3))
```

즉 세 타입 이상의 곱은 실제로 곱 타입을 중첩해 표현하고, 그 생성자도 쌍을 중첩해 표현한다.

:::


## {anchorName Sum}`Sum`
%%%
tag := "Sum"
%%%

데이터 타입 {anchorName Sum}`Sum`은 두 타입 중 한쪽의 값을 선택해서 담는 범용 타입이다.
예를 들어 {anchorTerm fragments}`Sum String Int` 값에는 {anchorName fragments}`String` 또는 {anchorName fragments}`Int`가 들어 있다.
{anchorName Prod}`Prod`와 마찬가지로 {anchorName Sum}`Sum`도 매우 범용적인 코드를 작성하거나, 코드의 작은 일부분에 적절한 전용 타입이 없거나, 표준 라이브러리에 쓸 만한 함수가 있을 때 적합하다.
대개는 목적에 맞게 귀납적 타입을 직접 정의하는 편이 코드를 읽고 유지 보수하기 쉽다.

:::paragraph
{anchorTerm Sumαβ}`Sum α β` 타입의 값은 {anchorName Sum}`α` 값에 생성자 {anchorName Sum}`inl`을 적용하거나 {anchorName Sum}`β` 값에 생성자 {anchorName Sum}`inr`을 적용해 만든다.

```anchor Sum
inductive Sum (α : Type) (β : Type) : Type where
  | inl : α → Sum α β
  | inr : β → Sum α β
```

두 이름은 각각 ‘왼쪽 포함 사상’(left injection)과 ‘오른쪽 포함 사상’(right injection)의 약자다.
{anchorName Prod}`Prod`에 데카르트 곱 표기를 쓰듯이 {anchorName SumSugar}`Sum`에는 동그라미 안에 더하기 기호를 넣은 표기를 쓴다. 따라서 {anchorTerm SumSugar}`α ⊕ β`는 {anchorTerm SumSugar}`Sum α β`를 달리 쓴 것이다.
{anchorName FakeSum}`Sum.inl`과 {anchorName FakeSum}`Sum.inr`에는 전용 구문이 없다.

:::

:::paragraph
예를 들어 반려동물의 이름을 개 이름과 고양이 이름 중 하나로 나타내려면 문자열 타입 두 개의 합으로 다음 타입을 정의할 수 있다.

```anchor PetName
def PetName : Type := String ⊕ String
```

실제 프로그램이라면 의미가 잘 드러나도록 생성자 이름을 지어 귀납적 데이터 타입을 따로 정의하는 편이 보통 더 낫다.
여기서는 개 이름에 {anchorName animals}`Sum.inl`을, 고양이 이름에 {anchorName animals}`Sum.inr`을 쓴다.
이 생성자들로 동물 이름의 리스트를 작성할 수 있다.

```anchor animals
def animals : List PetName :=
  [Sum.inl "Spot", Sum.inr "Tiger", Sum.inl "Fifi",
   Sum.inl "Rex", Sum.inr "Floof"]
```

:::

:::paragraph
패턴 매칭으로 두 생성자를 구별할 수 있다.
예를 들어 동물 이름 리스트에서 개의 수, 곧 {anchorName howManyDogs}`Sum.inl` 생성자의 개수를 세는 함수는 다음과 같다.

```anchor howManyDogs
def howManyDogs (pets : List PetName) : Nat :=
  match pets with
  | [] => 0
  | Sum.inl _ :: morePets => howManyDogs morePets + 1
  | Sum.inr _ :: morePets => howManyDogs morePets
```

함수 호출은 중위 연산자보다 먼저 평가하므로 {anchorTerm howManyDogsAdd}`howManyDogs morePets + 1`은 {anchorTerm howManyDogsAdd}`(howManyDogs morePets) + 1`과 같다.
예상대로 {anchor dogCount}`#eval howManyDogs animals`을 실행하면 {anchorInfo dogCount}`3`이 나온다.
:::

## {anchorName Unit}`Unit`
%%%
tag := "Unit"
%%%

:::paragraph
{anchorName Unit}`Unit`는 인수 없는 생성자 {anchorName Unit}`unit` 하나만 가진 *단위 타입*(unit type)이다.
다시 말해, 이 생성자에 아무 인수도 전달하지 않고 얻는 값 하나만 나타낸다.
{anchorName Unit}`Unit`의 정의는 다음과 같다.

```anchor Unit
inductive Unit : Type where
  | unit : Unit
```

:::

:::paragraph
{anchorName Unit}`Unit`는 그 자체로는 그다지 쓸모가 없어 보인다.
하지만 다형적 코드에서는 데이터가 없는 자리를 채우는 용도로 쓸 수 있다.
예를 들어 다음 귀납적 데이터 타입은 산술식을 나타낸다.

```anchor ArithExpr
inductive ArithExpr (ann : Type) : Type where
  | int : ann → Int → ArithExpr ann
  | plus : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
  | minus : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
  | times : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
```

타입 인수 {anchorName ArithExpr}`ann`은 주석(annotation)을 나타내며, 각 생성자에 주석을 붙인다.
파서가 만든 식에는 소스 코드에서의 위치를 주석으로 붙일 수 있다. 반환 타입이 {anchorTerm ArithExprEx}`ArithExpr SourcePos`이면 파서가 모든 부분식에 {anchorName ArithExprEx}`SourcePos`를 붙였다는 점이 보장된다.
반면 파서를 거치지 않고 만든 식에는 소스 위치가 없을 수 있으므로 타입을 {anchorTerm ArithExprEx}`ArithExpr Unit`으로 두면 된다.

:::

또 Lean의 모든 함수는 인수를 받으므로, 다른 언어에서 인수가 없는 함수는 Lean에서 {anchorName ArithExprEx}`Unit` 인수를 받는 함수로 나타낼 수 있다.
반환 타입 자리에 쓰이는 {anchorName ArithExprEx}`Unit`는 C 계열 언어의 {CSharp}`void`와 비슷하다.
C 계열 언어에서 {CSharp}`void`를 반환하는 함수는 호출한 쪽으로 제어를 돌려주되 의미 있는 값은 반환하지 않는다.
{anchorName ArithExprEx}`Unit`는 의도적으로 아무 정보도 담지 않는 값을 제공하므로, 타입 체계에 {CSharp}`void` 전용 기능을 추가하지 않고도 같은 상황을 표현할 수 있다.
단위 타입의 생성자는 빈 괄호로 쓸 수 있다. 즉 {anchorTerm unitParens}`() : Unit`이다.

## {lit}`Empty`
%%%
tag := "Empty"
%%%

{anchorName fragments}`Empty`는 생성자가 하나도 없는 *빈 타입*(empty type)이다.
어떤 함수 호출을 아무리 이어 가도 {anchorName fragments}`Empty` 타입의 값을 결과로 얻어 종료할 수는 없다. 따라서 이 타입으로 실행이 도달할 수 없는 코드를 나타낸다.

{anchorName fragments}`Empty`는 {anchorName fragments}`Unit`만큼 자주 쓰이지는 않지만 특정 상황에서 유용하다.
다형적 데이터 타입의 각 생성자가 타입 인수를 모두 쓰지는 않는 경우가 많다.
예를 들어 {anchorName animals}`Sum.inl`과 {anchorName animals}`Sum.inr`은 각각 {anchorName fragments}`Sum`의 타입 인수 중 하나만 쓴다.
{anchorName fragments}`Sum`의 타입 인수 하나를 {anchorName fragments}`Empty`로 지정하면 프로그램의 특정 지점에서 생성자 하나를 배제할 수 있다.
이렇게 하면 제약이 더 많은 상황에서도 범용 코드를 쓸 수 있다.

## 합, 곱, 단위라는 이름
%%%
tag := "sum-products-units"
%%%

일반적으로 생성자가 여럿인 타입을 _합 타입_, 하나뿐인 생성자가 여러 인수를 받는 타입을 {termAnchor "--tech-term-product-types"}[]{deftech (key := "product type")}[_곱 타입_]이라고 한다.
이 이름은 산술에서 말하는 합과 곱에서 왔다.
타입에 속하는 값의 개수가 유한할 때 그 관계가 가장 잘 보인다.
타입 {anchorName SumProd}`α`와 {anchorName SumProd}`β`에 서로 다른 값이 각각 $`n`개와 $`k`개 있다면, {anchorTerm SumProd}`α ⊕ β`에는 $`n + k`개, {anchorTerm SumProd}`α × β`에는 $`n \times k`개의 서로 다른 값이 있다.
예를 들어 {anchorName fragments}`Bool`의 값은 {anchorName BoolNames}`true`와 {anchorName BoolNames}`false` 두 개이고 {anchorName Unit}`Unit`의 값은 {anchorName BooloUnit}`Unit.unit` 하나다.
곱 {anchorTerm fragments}`Bool × Unit`의 값은 {anchorTerm BoolxUnit}`(true, Unit.unit)`와 {anchorTerm BoolxUnit}`(false, Unit.unit)` 두 개이고, 합 {anchorTerm fragments}`Bool ⊕ Unit`의 값은 {anchorTerm BooloUnit}`Sum.inl true`, {anchorTerm BooloUnit}`Sum.inl false`, {anchorTerm BooloUnit}`Sum.inr Unit.unit` 세 개다.
산술에서도 마찬가지로 $`2 \times 1 = 2`이고 $`2 + 1 = 3`이다.

# 마주칠 수 있는 메시지
%%%
tag := "polymorphism-messages"
%%%

:::paragraph
정의할 수 있는 모든 구조체나 귀납적 타입이 {anchorTerm Prod}`Type` 타입을 갖는 것은 아니다.
특히 생성자가 임의의 타입을 인수로 받는다면 귀납적 타입 자체는 다른 타입에 속해야 한다.
이럴 때는 대개 오류 메시지에 ‘universe levels’(유니버스 수준)라는 표현이 나온다.
예를 들어 다음 귀납적 타입을 정의하면

```anchor TypeInType
inductive MyType : Type where
  | ctor : (α : Type) → α → MyType
```

Lean은 다음 오류를 보고한다.

```anchorError TypeInType
Invalid universe level in constructor `MyType.ctor`: Parameter `α` has type
  Type
at universe level
  2
which is not less than or equal to the inductive type's resulting universe level
  1
```

왜 이런 제약이 있는지, 정의를 어떻게 수정해야 하는지는 뒤의 장에서 다룬다.
지금은 타입을 생성자의 인수로 넘기던 자리를 귀납적 타입 전체의 매개변수로 옮겨 보자.
:::

:::paragraph
마찬가지로 생성자의 인수가 함수이고, 그 함수가 지금 정의하는 데이터 타입을 인수로 받으면 Lean은 정의를 거부한다.
예를 들어 다음 정의는

```anchor Positivity
inductive MyType : Type where
  | ctor : (MyType → Int) → MyType
```

다음 메시지를 낸다.

```anchorError Positivity
(kernel) arg #1 of 'MyType.ctor' has a non positive occurrence of the datatypes being declared
```

기술적인 이유로 이런 데이터 타입을 허용하면 Lean 내부 논리를 무너뜨릴 여지가 생겨 정리 증명기로 쓸 수 없게 될 수 있다.
:::

:::paragraph
매개변수 두 개를 받는 재귀 함수에서는 두 값을 쌍으로 묶어 패턴 매칭하지 말고 각 매개변수에 독립적으로 매칭해야 한다.
둘을 묶으면 재귀 호출의 인수가 더 작은 값인지 검사하는 Lean의 기능이 입력값과 재귀 호출 인수 사이의 관계를 알아보지 못한다.
예를 들어 두 리스트의 길이가 같은지 판별하는 다음 함수 정의를 Lean은 거부한다.

```anchor sameLengthPair
def sameLength (xs : List α) (ys : List β) : Bool :=
  match (xs, ys) with
  | ([], []) => true
  | (x :: xs', y :: ys') => sameLength xs' ys'
  | _ => false
```

오류 메시지는 다음과 같다.

```anchorError sameLengthPair
fail to show termination for
  sameLength
with errors
failed to infer structural recursion:
Not considering parameter α of sameLength:
  it is unchanged in the recursive calls
Not considering parameter β of sameLength:
  it is unchanged in the recursive calls
Cannot use parameter xs:
  failed to eliminate recursive application
    sameLength xs' ys'
Cannot use parameter ys:
  failed to eliminate recursive application
    sameLength xs' ys'


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
              xs ys
1) 1760:28-46  ?  ?
Please use `termination_by` to specify a decreasing measure.
```

패턴 매칭을 중첩하면 해결할 수 있다.

```anchor sameLengthOk1
def sameLength (xs : List α) (ys : List β) : Bool :=
  match xs with
  | [] =>
    match ys with
    | [] => true
    | _ => false
  | x :: xs' =>
    match ys with
    | y :: ys' => sameLength xs' ys'
    | _ => false
```

다음 절에서 설명할 {ref "simultaneous-matching"}[동시 패턴 매칭]을 쓰면 좀 더 깔끔하게 해결할 때가 많다.
:::

:::paragraph
귀납적 타입의 인수를 빠뜨렸을 때도 이해하기 어려운 메시지가 나올 수 있다.
예를 들어 {anchorTerm MissingTypeArg}`ctor`의 타입에서 {anchorName MissingTypeArg}`MyType`에 {anchorName MissingTypeArg}`α`를 전달하지 않으면

```anchor MissingTypeArg
inductive MyType (α : Type) : Type where
  | ctor : α → MyType
```

Lean은 다음과 같은 오류를 보고한다.

```anchorError MissingTypeArg
type expected, got
  (MyType : Type → Type)
```

오류 메시지의 뜻은 {anchorName MissingTypeArg}`MyType`의 타입인 {anchorTerm MissingTypeArgT}`Type → Type`가 그 자체로 타입들의 범주를 나타내지는 않는다는 것이다.
{anchorName MissingTypeArg}`MyType`에 인수를 전달해야 비로소 하나의 타입이 된다.

:::

:::paragraph
정의의 타입 시그니처 등 다른 자리에서 타입 인수를 생략해도 같은 메시지가 나올 수 있다.

```anchor MyTypeDef
inductive MyType (α : Type) : Type where
  | ctor : α → MyType α
```

```anchor MissingTypeArg2
def ofFive : MyType := ctor 5
```

```anchorError MissingTypeArg2
type expected, got
  (MyType : Type → Type)
```

:::

:::paragraph
다형적 타입을 쓰는 식을 평가할 때 Lean이 결과값을 표시하지 못할 수 있다.
{anchorTerm evalAxe}`#eval` 명령은 주어진 식을 평가하고 그 식의 타입을 보고 결과를 어떻게 표시할지 정한다.
함수 등 일부 타입에서는 이 과정이 실패하지만, 그 밖의 대다수 타입에서는 Lean이 표시용 코드를 자동으로 생성할 수 있다.
예를 들어 {anchorName WoodSplittingTool}`WoodSplittingTool`에 대해서는 표시용 코드를 따로 제공할 필요가 없다.
```anchor WoodSplittingTool
inductive WoodSplittingTool where
  | axe
  | maul
  | froe
```
```anchor evalAxe
#eval WoodSplittingTool.axe
```
```anchorInfo evalAxe
WoodSplittingTool.axe
```
다만 이 자동화에도 한계가 있다.
{anchorName allTools}`allTools`은 세 도구를 모두 담은 리스트다.
```anchor allTools
def allTools : List WoodSplittingTool := [
  WoodSplittingTool.axe,
  WoodSplittingTool.maul,
  WoodSplittingTool.froe
]
```
이 리스트를 평가하면 오류가 난다.
```anchor evalAllTools
#eval allTools
```
```anchorError evalAllTools
Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  List WoodSplittingTool
```
Lean이 내부 표에서 찾아낸 코드를 써서 리스트를 표시하려는데, 이 코드는 {anchorName WoodSplittingTool}`WoodSplittingTool`의 값을 표시할 코드가 이미 있어야 동작하기 때문이다.
{anchorTerm evalAllTools}`#eval`을 처리하는 마지막 순간까지 기다리는 대신 데이터 타입 정의에 {anchorTerm Firewood}`deriving Repr`를 덧붙여 정의 시점에 표시용 코드를 생성하도록 하면 해결할 수 있다.
```anchor Firewood
inductive Firewood where
  | birch
  | pine
  | beech
deriving Repr
```
이제 {anchorName Firewood}`Firewood` 값의 리스트를 평가하면 성공한다.
```anchor allFirewood
def allFirewood : List Firewood := [
  Firewood.birch,
  Firewood.pine,
  Firewood.beech
]
```
```anchor evalAllFirewood
#eval allFirewood
```
```anchorInfo evalAllFirewood
[Firewood.birch, Firewood.pine, Firewood.beech]
```
:::

# 연습문제
%%%
tag := "polymorphism-exercises"
%%%

 * 리스트에서 마지막 원소를 찾는 함수를 작성하라. 반환 타입은 {anchorName fragments}`Option`을 사용하라.
 * 주어진 술어를 만족하는 첫 번째 원소를 리스트에서 찾는 함수를 작성하라. 정의는 {anchorTerm List.findFirst?Ex}`def List.findFirst? {α : Type} (xs : List α) (predicate : α → Bool) : Option α := …`로 시작하라.
 * 쌍의 두 필드를 서로 바꾸는 함수 {anchorName Prod.switchEx}`Prod.switch`를 작성하라. 정의는 {anchor Prod.switchEx}`def Prod.switch {α β : Type} (pair : α × β) : β × α := …`로 시작하라.
 * {anchorName PetName}`PetName` 예제를 직접 정의한 데이터 타입으로 다시 작성하고 {anchorName Sum}`Sum`을 쓴 버전과 비교하라.
 * 두 리스트를 하나의 쌍 리스트로 결합하는 함수 {anchorName zipEx}`zip`을 작성하라. 결과 리스트의 길이는 두 입력 중 짧은 쪽의 길이와 같아야 한다. 정의는 {anchor zipEx}`def zip {α β : Type} (xs : List α) (ys : List β) : List (α × β) := …`로 시작하라.
 * 리스트의 처음 $`n`개 원소를 반환하는 다형적 함수 {anchorName takeOne}`take`를 작성하라. $`n`의 타입은 {anchorName fragments}`Nat`이다. 입력 리스트의 길이가 $`n`보다 짧으면 리스트 전체를 반환하라. {anchorTerm takeThree}`#eval take 3 ["bolete", "oyster"]`의 결과는 {anchorInfo takeThree}`["bolete", "oyster"]`, {anchor takeOne}`#eval take 1 ["bolete", "oyster"]`의 결과는 {anchorInfo takeOne}`["bolete"]`이어야 한다.
 * 타입과 산술의 대응을 이용해 곱을 합에 대해 분배하는 함수를 작성하라. 타입은 {anchorTerm distr}`α × (β ⊕ γ) → (α × β) ⊕ (α × γ)`이어야 한다.
 * 타입과 산술의 대응을 이용해 2를 곱한 결과를 합으로 바꾸는 함수를 작성하라. 타입은 {anchorTerm distr}`Bool × α → α ⊕ α`이어야 한다.
