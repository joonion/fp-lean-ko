module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Universes"

#doc (Manual) "유니버스" =>
%%%
file := "Universes"
tag := "universe-levels"
%%%

지금까지는 설명을 단순하게 하려고 Lean의 중요한 기능 하나를 자세히 다루지 않았다. 바로 _유니버스_(universe)다. 유니버스는 다른 타입을 분류하는 타입이다. 이미 익숙한 유니버스로는 {anchorTerm TypeType}`Type`과 {anchorTerm PropType}`Prop`가 있다. {anchorTerm SomeTypes}`Type`은 {anchorName SomeTypes}`Nat`, {anchorTerm SomeTypes}`String`, {anchorTerm SomeTypes}`Int → String × Char`, {anchorTerm SomeTypes}`IO Unit` 같은 일반 타입을 분류한다. {anchorTerm PropType}`Prop`는 {anchorTerm SomeTypes}`"nisse" = "elf"`이나 {anchorTerm SomeTypes}`3 > 2`처럼 참일 수도 거짓일 수도 있는 명제를 분류한다. {anchorTerm PropType}`Prop`의 타입은 {anchorTerm SomeTypes}`Type`이다.
```anchor PropType
#check Prop
```
```anchorInfo PropType
Prop : Type
```

기술적인 이유로 이 둘 이외에도 유니버스가 더 필요하다. 특히 {anchorTerm SomeTypes}`Type` 자체의 타입이 {anchorTerm SomeTypes}`Type`일 수는 없다. 이를 허용하면 논리적 역설을 구성할 수 있어 Lean을 정리 증명기로 쓰기 어려워진다.

이를 엄밀하게 보이는 논증은 _지라르의 역설_(Girard's paradox)로 알려져 있다. 이와 관련해 더 잘 알려진 것으로 _러셀의 역설_(Russell's paradox)이 있다. 러셀의 역설은 초기 집합론에 모순이 있음을 보이는 데 쓰였다. 당시 집합론에서는 성질 하나를 주어 집합을 정의할 수 있었다. 예를 들어 빨간 것 전체의 집합, 과일 전체의 집합, 자연수 전체의 집합, 심지어 모든 집합의 집합도 생각할 수 있다. 집합이 주어지면 어떤 대상이 그 집합의 원소인지 물을 수 있다. 파랑새는 빨간 것 전체의 집합에 속하지 않지만, 빨간 것 전체의 집합은 모든 집합의 집합에 속한다. 심지어 모든 집합의 집합은 자기 자신도 원소로 갖는다.

그렇다면 자기 자신을 원소로 갖지 않는 집합 전체의 집합은 어떨까? 빨간 것 전체의 집합은 그 자체가 빨갛지 않으므로 여기에 속한다. 모든 집합의 집합은 자기 자신을 원소로 가지므로 여기에 속하지 않는다. 그런데 지금 정의한 집합 자신은 어떨까? 자기 자신을 원소로 갖는다면 정의에 따라 자기 자신을 원소로 가질 수 없다. 반대로 자기 자신을 원소로 갖지 않는다면 정의에 따라 자기 자신을 원소로 가져야 한다.

모순이다. 애초의 가정에 문제가 있었다는 뜻이다. 구체적으로는 임의의 성질을 주어 집합을 만들 수 있게 한 규칙이 지나치게 강했다. 이후의 집합론에서는 집합을 만드는 방법을 제한해 이 역설을 해소했다.

{anchorTerm SomeTypes}`Type`에 {anchorTerm SomeTypes}`Type`이라는 타입을 부여하는 의존 타입 이론에서도 비슷한 역설을 구성할 수 있다. Lean의 논리적 토대가 일관성을 갖추고 수학에 쓸 수 있으려면 {anchorTerm SomeTypes}`Type`에는 다른 타입이 있어야 한다. 그 타입을 {anchorTerm SomeTypes}`Type 1`이라고 한다.
```anchor TypeType
#check Type
```
```anchorInfo TypeType
Type : Type 1
```
마찬가지로 {anchorTerm Type1Type}`Type 1`의 타입은 {anchorTerm Type1Type}`Type 2`이고, {anchorTerm Type2Type}`Type 2`의 타입은 {anchorTerm Type2Type}`Type 3`이며, {anchorTerm Type3Type}`Type 3`의 타입은 {anchorTerm Type3Type}`Type 4`이다. 이런 식으로 계속 이어진다.

함수 타입은 인수 타입과 반환 타입을 모두 담을 수 있는 가장 작은 유니버스에 속한다. 따라서 {anchorTerm NatNatType}`Nat → Nat`은 {anchorTerm NatNatType}`Type`에, {anchorTerm Fun00Type}`Type → Type`은 {anchorTerm Fun00Type}`Type 1`에, {anchorTerm Fun12Type}`Type 1 → Type 2`는 {anchorTerm Fun12Type}`Type 3`에 속한다.

여기에는 예외가 하나 있다. 함수의 반환 타입이 {anchorTerm PropType}`Prop`에 속하면 인수의 타입이 {anchorTerm SomeTypes}`Type`이나 심지어 {anchorTerm SomeTypes}`Type 1`처럼 더 큰 유니버스에 속하더라도 함수 타입 전체는 {anchorTerm PropType}`Prop`에 속한다. 따라서 일반 타입의 값에 대해 술어가 성립한다고 서술하는 명제도 {anchorTerm PropType}`Prop`에 속한다. 예를 들어 {anchorTerm FunPropType}`(n : Nat) → n = n + 0`는 {anchorTerm SomeTypes}`Nat` 값을 받아 그 값이 자신에 0을 더한 값과 같다는 증거를 반환하는 함수의 타입이다. {anchorTerm SomeTypes}`Nat`은 {anchorTerm SomeTypes}`Type`에 속하지만 이 규칙에 따라 전체 함수 타입은 {anchorTerm FunPropType}`Prop`에 속한다. 마찬가지로 {anchorTerm SomeTypes}`Type`은 {anchorTerm SomeTypes}`Type 1`에 속하지만 함수 타입 {anchorTerm FunTypePropType}`Type → 2 + 2 = 4`는 여전히 {anchorTerm FunTypePropType}`Prop`에 속한다.

# 사용자 정의 타입
%%%
tag := "inductive-type-universes"
%%%

구조체나 귀납적 데이터 타입을 선언할 때 어느 유니버스에 속할지 명시할 수 있다. Lean은 각 데이터 타입에 대해 유니버스가 충분히 커서 그 데이터 타입이 자기 타입을 담는 역설이 생기지 않는지 검사한다. 예를 들어 다음 선언에서는 {anchorName MyList1}`MyList`도 타입 인수 {anchorName MyList1}`α`도 {anchorTerm SomeTypes}`Type`에 속하도록 지정한다.

```anchor MyList1
inductive MyList (α : Type) : Type where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```
{anchorTerm MyList1Type}`MyList` 자체의 타입은 {anchorTerm MyList1Type}`Type → Type`이다. 따라서 여기에 타입 자체를 담을 수는 없다. 그러려면 인수가 {anchorTerm SomeTypes}`Type`이어야 하는데, 이는 {anchorTerm SomeTypes}`Type 1`에 속하기 때문이다.
```anchor myListNat1Err
def myListOfNat : MyList Type :=
  .cons Nat .nil
```
```anchorError myListNat1Err
Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  MyList Type
```

{anchorName MyList2}`MyList`의 인수가 {anchorTerm MyList2}`Type 1`에 속하도록 바꾸기만 하면 Lean은 정의를 받아들이지 않는다.
```anchor MyList2
inductive MyList (α : Type 1) : Type where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```
```anchorError MyList2
Invalid universe level in constructor `MyList.cons`: Parameter has type
  α
at universe level
  2
which is not less than or equal to the inductive type's resulting universe level
  1
```
이 오류는 {anchorTerm MyList2}`cons`의 인수 중 타입이 {anchorName MyList2}`α`인 인수가 {anchorName MyList2}`MyList`보다 큰 유니버스에서 왔기 때문에 발생한다. {anchorName MyList2}`MyList` 자체를 {anchorTerm SomeTypes}`Type 1`에 두면 이 문제는 해결된다. 하지만 이제 {anchorTerm SomeTypes}`Type`을 기대하는 문맥에서는 {anchorName MyList2}`MyList`를 쓰기가 불편해진다.

어떤 데이터 타입 정의를 허용할지 결정하는 세부 규칙은 다소 복잡하다. 보통은 인수들이 속한 유니버스 중 가장 큰 곳에 데이터 타입을 두고 시작하는 편이 쉽다. Lean이 정의를 받아들이지 않으면 수준을 하나 올려 보자. 대개는 그것으로 충분하다.

# 유니버스 다형성
%%%
tag := "universe-polymorphism"
%%%

데이터 타입의 유니버스를 고정하면 코드를 중복해서 써야 할 수 있다. {anchorName MyList1}`MyList`의 타입을 {anchorTerm MyList1Type}`Type → Type`으로 정하면 타입 자체를 원소로 갖는 리스트에는 쓸 수 없다. {anchorTerm MyList15Type}`Type 1 → Type 1`로 정하면 이번에는 타입의 리스트를 원소로 갖는 리스트에 쓸 수 없다. {anchorTerm SomeTypes}`Type`, {anchorTerm SomeTypes}`Type 1`, {anchorTerm Type2Type}`Type 2`에 각각 쓸 데이터 타입을 복사해 만드는 대신 _유니버스 다형성_(universe polymorphism)을 이용하면 같은 정의를 여러 유니버스에서 쓸 수 있다.

보통의 다형 타입에서는 정의 안에 타입을 나타내는 변수를 둔다. Lean이 상황에 따라 서로 다른 타입을 그 자리에 채울 수 있어 같은 정의를 여러 타입에 쓸 수 있다. 마찬가지로 유니버스 다형성에서는 변수가 유니버스를 나타낸다. Lean이 그 자리에 서로 다른 유니버스를 채우므로 같은 정의를 여러 유니버스에서 쓸 수 있다. 타입 인수의 이름에 흔히 그리스 문자를 쓰듯이 유니버스 인수의 이름에는 관례상 {lit}`u`, {lit}`v`, {lit}`w`를 쓴다.

다음 {anchorName MyList3}`MyList` 정의는 유니버스 수준을 고정하지 않고 변수 {anchorTerm MyList3}`u`로 임의의 수준을 나타낸다. 이렇게 정의한 데이터 타입을 {anchorTerm SomeTypes}`Type`에서 쓰면 {anchorTerm MyList3}`u`는 {lit}`0`이고, {anchorTerm Fun12Type}`Type 3`에서 쓰면 {anchorTerm MyList3}`u`는 {lit}`3`이다.

```anchor MyList3
inductive MyList (α : Type u) : Type u where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```

이제 같은 {anchorName MyList3}`MyList` 정의로 자연수 값도, 자연수 타입 자체도 담을 수 있다.

```anchor myListOfNat3
def myListOfNumbers : MyList Nat :=
  .cons 0 (.cons 1 .nil)

def myListOfNat : MyList Type :=
  .cons Nat .nil
```
심지어 자기 자신도 담을 수 있다.

```anchor myListOfList3
def myListOfList : MyList (Type → Type) :=
  .cons MyList .nil
```

이러면 논리적 역설을 만들 수 있을 것처럼 보인다. 애초에 유니버스를 도입한 목적이 자기 자신을 참조하는 타입을 배제하는 데 있지 않았던가? 사실 내부적으로는 {anchorName MyList3}`MyList`가 등장할 때마다 유니버스 수준 인수가 주어진다. 유니버스 다형성을 갖춘 {anchorName MyList3}`MyList`의 정의가 사실상 수준마다 데이터 타입의 _복사본_을 하나씩 만들고, 수준 인수로 어느 복사본을 쓸지 고르는 셈이다. 수준 인수는 점과 중괄호로 표기한다. 예를 들면 {anchorTerm MyListDotZero}`MyList.{0} : Type → Type`, {anchorTerm MyListDotOne}`MyList.{1} : Type 1 → Type 1`, {anchorTerm MyListDotTwo}`MyList.{2} : Type 2 → Type 2`와 같다.

수준을 명시하면 앞의 예는 다음과 같다.

```anchor myListOfList3Expl
def myListOfNumbers : MyList.{0} Nat :=
  .cons 0 (.cons 1 .nil)

def myListOfNat : MyList.{1} Type :=
  .cons Nat .nil

def myListOfList : MyList.{1} (Type → Type) :=
  .cons MyList.{0} .nil
```

유니버스 다형성을 갖춘 정의가 여러 타입을 인수로 받을 때는 인수마다 수준 변수를 따로 두어야 가장 유연하게 쓸 수 있다. 예를 들어 수준 인수가 하나인 {anchorName SumNoMax}`Sum`을 다음과 같이 정의할 수 있다.

```anchor SumNoMax
inductive Sum (α : Type u) (β : Type u) : Type u where
  | inl : α → Sum α β
  | inr : β → Sum α β
```
이 정의는 여러 수준에서 쓸 수 있다.

```anchor SumPoly
def stringOrNat : Sum String Nat := .inl "hello"

def typeOrType : Sum Type Type := .inr Nat
```
다만 두 인수가 같은 유니버스에 속해야 한다.
```anchor stringOrTypeLevels
def stringOrType : Sum String Type := .inr Nat
```
```anchorError stringOrTypeLevels
Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  Sum String Type
```

두 타입 인수의 유니버스 수준에 서로 다른 변수를 쓰고 결과 데이터 타입을 둘 중 큰 유니버스에 두면 이 정의를 더 유연하게 만들 수 있다.

```anchor SumMax
inductive Sum (α : Type u) (β : Type v) : Type (max u v) where
  | inl : α → Sum α β
  | inr : β → Sum α β
```
이제 서로 다른 유니버스에 속하는 인수에도 {anchorName SumMax}`Sum`을 쓸 수 있다.

```anchor stringOrTypeSum
def stringOrType : Sum String Type := .inr Nat
```

Lean이 유니버스 수준을 기대하는 자리에는 다음 중 어느 것이든 쓸 수 있다.
 * {lit}`0`이나 {lit}`1` 같은 구체적인 수준
 * {anchorTerm SumMax}`u`나 {anchorTerm SumMax}`v`처럼 수준을 나타내는 변수
 * 두 수준 중 큰 값. 두 수준에 {anchorTerm SumMax}`max`를 적용해 쓴다.
 * 한 수준 올린 값. {anchorTerm someTrueProps}`+ 1`을 붙여 쓴다.

## 유니버스 다형성을 갖춘 정의 작성하기
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Universes--Universe-Polymorphism--Writing-Universe-Polymorphic-Definitions"
%%%

지금까지 이 책에서 정의한 데이터 타입은 모두 데이터를 담는 가장 작은 유니버스인 {anchorTerm SomeTypes}`Type`에 속했다. Lean 표준 라이브러리의 다형 데이터 타입인 {anchorName SomeTypes}`List`와 {anchorName SumMax}`Sum`을 소개할 때도 유니버스 다형성을 생략한 버전을 만들었다. 실제 정의는 유니버스 다형성을 이용해 타입 자체를 다루는 프로그램과 일반 값을 다루는 프로그램이 코드를 재사용할 수 있게 한다.

유니버스 다형성을 갖춘 타입을 작성할 때 참고할 만한 지침이 몇 가지 있다. 먼저 서로 독립적인 타입 인수에는 유니버스 변수를 따로 둔다. 그러면 더 다양한 인수에 정의를 적용할 수 있어 코드 재사용의 폭이 넓어진다. 둘째, 전체 타입은 보통 유니버스 변수의 최댓값이나 그보다 한 수준 높은 유니버스에 둔다. 먼저 작은 쪽을 시도해 보자. 마지막으로 새 타입은 가능한 한 작은 유니버스에 두는 편이 다른 문맥에서 더 유연하게 쓰기에 좋다. {anchorTerm SomeTypes}`Nat`이나 {anchorName SomeTypes}`String`처럼 다형성이 없는 타입은 바로 {anchorTerm Type0Type}`Type 0`에 둘 수 있다.

## {anchorTerm PropType}`Prop`와 다형성
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Universes--Universe-Polymorphism--Prop--and-Polymorphism"
%%%


{anchorTerm SomeTypes}`Type`, {anchorTerm SomeTypes}`Type 1` 등이 프로그램과 데이터를 분류하는 타입을 나타내듯이 {anchorTerm PropType}`Prop`는 논리 명제를 분류한다. {anchorTerm PropType}`Prop`에 속하는 타입은 어떤 것이 명제가 참이라는 증거로 인정되는지를 나타낸다. 명제는 여러 면에서 일반 타입과 비슷하다. 귀납적으로 선언할 수도 있고 생성자가 있을 수도 있으며 함수가 명제를 인수로 받을 수도 있다. 하지만 데이터와 달리 명제가 참이라는 증거는 대개 _무엇을_ 제시했는지보다 증거를 _제시했다는 사실_이 중요하다. 반면 프로그램이 {anchorTerm SomeTypes}`Nat` 값을 반환할 때는 그 값이 _올바른_ {anchorTerm SomeTypes}`Nat` 값인지가 아주 중요하다.

{anchorTerm PropType}`Prop`는 유니버스 계층의 맨 아래에 있고 {anchorTerm PropType}`Prop`의 타입은 {anchorTerm SomeTypes}`Type`이다. 따라서 {anchorTerm SomeTypes}`Nat`을 {anchorName SomeTypes}`List`의 인수로 쓸 수 있는 것과 같은 이유로 {anchorTerm PropType}`Prop`도 인수로 쓸 수 있다. 명제의 리스트는 타입이 {anchorTerm SomeTypes}`List Prop`이다.

```anchor someTrueProps
def someTruePropositions : List Prop := [
  1 + 1 = 2,
  "Hello, " ++ "world!" = "Hello, world!"
]
```
유니버스 인수를 명시하면 {anchorTerm PropType}`Prop`의 타입이 {anchorTerm SomeTypes}`Type`임을 확인할 수 있다.

```anchor someTruePropsExp
def someTruePropositions : List.{0} Prop := [
  1 + 1 = 2,
  "Hello, " ++ "world!" = "Hello, world!"
]
```

내부적으로는 {anchorTerm PropType}`Prop`와 {anchorTerm SomeTypes}`Type`이 {anchorTerm SomeTypes}`Sort`라는 하나의 계층을 이룬다. {anchorTerm PropType}`Prop`는 {anchorTerm sorts}`Sort 0`과 같고, {anchorTerm Type0Type}`Type 0`은 {anchorTerm sorts}`Sort 1`과 같으며, {anchorTerm SomeTypes}`Type 1`은 {anchorTerm sorts}`Sort 2`와 같다. 이런 식으로 계속 이어진다. 실제로 {anchorTerm sorts}`Type u`는 {anchorTerm sorts}`Sort (u+1)`과 같다. Lean 프로그램을 작성할 때는 이 사실이 대개 중요하지 않지만 오류 메시지에는 가끔 나타나고, {anchorName sorts}`CoeSort` 클래스의 이름도 여기서 왔다. 또 {anchorTerm PropType}`Prop`를 {anchorTerm sorts}`Sort 0`으로 나타내면 유용하게 쓸 수 있는 유니버스 연산이 하나 더 있다. 유니버스 수준 {lit}`imax u v`는 {anchorTerm sorts}`v`가 {lit}`0`이면 {lit}`0`이고, 그렇지 않으면 {anchorTerm sorts}`u`와 {anchorTerm sorts}`v` 중 큰 값이다. {anchorTerm sorts}`Sort`와 이 연산을 함께 쓰면 {anchorTerm PropType}`Prop`와 {anchorTerm SomeTypes}`Type` 유니버스 사이에서 최대한 폭넓게 쓸 코드를 작성할 때 {anchorTerm PropType}`Prop`에 속하는 타입을 반환하는 함수의 특수 규칙을 표현할 수 있다.

# 실제 코드에서의 다형성
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Universes--Polymorphism-in-Practice"
%%%

이제부터는 Lean 표준 라이브러리의 관례에 맞춰 다형 데이터 타입, 구조체, 클래스를 정의할 때 유니버스 다형성을 사용한다. 덕분에 {moduleName}`Functor`, {anchorName next}`Applicative`, {anchorName next}`Monad` 클래스의 전체 정의도 실제 라이브러리와 일치하는 형태로 제시할 수 있다.
