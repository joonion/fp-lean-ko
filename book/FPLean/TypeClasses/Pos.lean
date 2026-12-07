module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "양수" =>
%%%
file := "Positive-Numbers"
tag := "positive-numbers"
%%%

어떤 응용에서는 양수만 의미가 있다.
예를 들어 컴파일러와 인터프리터가 소스 위치를 나타낼 때 줄 번호와 열 번호는 보통 1부터 시작한다. 비어 있지 않은 리스트만 표현하는 데이터 타입이라면 그 길이가 0일 수도 없다.
자연수를 쓰면서 코드 곳곳에 값이 0이 아니라는 검사를 넣기보다는, 양수만 나타내는 데이터 타입을 설계하는 편이 유용할 수 있다.

양수를 표현하는 한 가지 방법은 {anchorTerm chapterIntro}`Nat`과 비슷한 타입을 정의하되 기저 사례를 {anchorTerm Nat.zero}`zero` 대신 {anchorTerm Pos}`one`으로 두는 것이다.

```anchor Pos
inductive Pos : Type where
  | one : Pos
  | succ : Pos → Pos
```
이 데이터 타입은 원하는 값들만 정확히 표현하지만 쓰기에 그다지 편하지 않다.
예를 들어 수 리터럴은 거부된다.
```anchor sevenOops
def seven : Pos := 7
```
```anchorError sevenOops
failed to synthesize instance of type class
  OfNat Pos 7
numerals are polymorphic in Lean, but the numeral `7` cannot be used in a context where the expected type is
  Pos
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
그 대신 생성자를 직접 써야 한다.
```anchor seven
def seven : Pos :=
  Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ Pos.one)))))
```

덧셈과 곱셈을 쓰려고 해도 뜻대로 되지 않는다.
```anchor fourteenOops
def fourteen : Pos := seven + seven
```
```anchorError fourteenOops
failed to synthesize instance of type class
  HAdd Pos Pos ?m.3

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
```anchor fortyNineOops
def fortyNine : Pos := seven * seven
```
```anchorError fortyNineOops
failed to synthesize instance of type class
  HMul Pos Pos ?m.3

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

오류 메시지는 모두 {lit}`failed to synthesize`로 시작한다.
오버로딩할 수 있는 연산인데 필요한 구현이 없다는 뜻이다. 메시지를 보면 어느 타입 클래스를 구현해야 하는지 알 수 있다.

# 클래스와 인스턴스
%%%
tag := "classes-and-instances"
%%%

타입 클래스는 이름과 매개변수, 그리고 {termAnchor "--tech-term-methods"}[]{deftech (key := "method")}[*메서드*](method)들로 이루어진다.
매개변수는 어느 타입에 대해 오버로딩을 정의하는지 나타내며, 메서드는 오버로딩할 수 있는 각 연산의 이름과 타입 시그니처를 정한다.
여기서도 객체 지향 언어의 용어와 뜻이 겹치지 않는 부분이 있다.
객체 지향 프로그래밍에서 메서드는 본질적으로 메모리의 특정 객체에 연결된 함수로서 그 객체의 비공개 상태에 특별히 접근할 수 있다. 객체는 메서드를 통해 사용한다.
Lean에서 메서드는 오버로딩할 수 있도록 선언한 연산을 뜻하며, 객체나 값 또는 비공개 필드와 특별한 관계가 없다.

덧셈을 오버로딩하는 한 방법은 {anchorName Plus}`Plus`라는 타입 클래스를 정의하고 덧셈 메서드의 이름을 {anchorName Plus}`plus`로 짓는 것이다.
{anchorTerm chapterIntro}`Nat`에 대한 {anchorTerm Plus}`Plus` 인스턴스를 정의하고 나면 {anchorName plusNatFiveThree}`Plus.plus`로 {anchorTerm chapterIntro}`Nat` 값 둘을 더할 수 있다.
```anchor plusNatFiveThree
#eval Plus.plus 5 3
```
```anchorInfo plusNatFiveThree
8
```
인스턴스를 더 추가하면 {anchorName plusNatFiveThree}`Plus.plus`에 전달할 수 있는 인수의 타입도 늘어난다.

다음 타입 클래스 선언에서 클래스 이름은 {anchorName Plus}`Plus`이고, 매개변수는 {anchorTerm Plus}`α : Type` 하나, 메서드는 {anchorTerm Plus}`plus : α → α → α` 하나다.

```anchor Plus
class Plus (α : Type) where
  plus : α → α → α
```
이 선언으로 타입 {anchorName Plus}`α`에 따라 연산을 오버로딩하는 타입 클래스 {anchorName Plus}`Plus`가 생긴다.
오버로딩할 연산은 {anchorName Plus}`plus` 하나이며 {anchorName Plus}`α` 값 두 개를 받아 {anchorName Plus}`α` 값을 반환한다.

타입이 일급 값인 것처럼 타입 클래스도 일급 값이다. 실제로 타입 클래스는 타입의 한 종류다.
{anchorTerm PlusType}`Plus`의 타입은 {anchorTerm PlusType}`Type → Type`다. 타입({anchorName Plus}`α`)을 인수로 받아, {anchorName Plus}`α`에 대해 {anchorName Plus}`Plus`의 연산을 어떻게 오버로딩할지 기술하는 새로운 타입을 만들기 때문이다.


특정 타입에 맞게 {anchorName PlusNat}`plus`를 오버로딩하려면 인스턴스를 작성한다.

```anchor PlusNat
instance : Plus Nat where
  plus := Nat.add
```
{anchorTerm PlusNat}`instance` 뒤의 콜론을 보면 {anchorTerm PlusNat}`Plus Nat`이 실제로 타입이라는 것을 알 수 있다.
클래스 {anchorName Plus}`Plus`의 각 메서드에는 {anchorTerm PlusNat}`:=`로 값을 지정해야 한다.
여기에는 {anchorName PlusNat}`plus`라는 메서드 하나만 있다.

타입 클래스의 메서드는 기본적으로 클래스와 같은 이름의 이름 공간에 정의된다.
사용할 때 클래스 이름을 앞에 적지 않아도 되도록 {anchorTerm openPlus}`open`으로 이름 공간을 열어 두면 편리할 때가 있다.
{kw}`open` 명령에서 소괄호를 쓰면 그 이름 공간에서 지정한 이름만 접두어 없이 쓸 수 있다.

```anchor openPlus
open Plus (plus)
```
```anchor plusNatFiveThreeAgain
#eval plus 5 3
```
```anchorInfo plusNatFiveThreeAgain
8
```

{anchorName PlusPos}`Pos`의 덧셈 함수와 {anchorTerm PlusPos}`Plus Pos` 인스턴스를 정의하면 {anchorName PlusPos}`plus`로 {anchorName PlusPos}`Pos` 값도, {anchorTerm chapterIntro}`Nat` 값도 더할 수 있다.

```anchor PlusPos
def Pos.plus : Pos → Pos → Pos
  | Pos.one, k => Pos.succ k
  | Pos.succ n, k => Pos.succ (n.plus k)

instance : Plus Pos where
  plus := Pos.plus

def fourteen : Pos := plus seven seven
```

아직 {anchorTerm PlusFloat}`Plus Float` 인스턴스는 없다. 그래서 {anchorName plusFloatFail}`plus`로 두 부동소수점 수를 더하려 하면 익숙한 오류 메시지가 나온다.
```anchor plusFloatFail
#eval plus 5.2 917.25861
```
```anchorError plusFloatFail
failed to synthesize instance of type class
  Plus Float

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
이런 오류는 Lean이 주어진 타입 클래스의 인스턴스를 찾지 못했다는 뜻이다.

# 덧셈 오버로딩
%%%
tag := "overloaded-addition"
%%%

Lean의 내장 덧셈 연산자는 타입 클래스 {anchorName chapterIntro}`HAdd`의 연산을 간편하게 적는 *구문 설탕*(syntactic sugar)이다. 이 클래스는 덧셈의 두 인수 타입이 달라도 허용한다.
{anchorName chapterIntro}`HAdd`는 ‘이종 덧셈’(heterogeneous addition)의 약자다.
예를 들어 {anchorName chapterIntro}`HAdd` 인스턴스를 작성해 {anchorName chapterIntro}`Nat`을 {anchorName fiveZeros}`Float`에 더한 결과로 새 {anchorName fiveZeros}`Float` 값을 얻을 수 있다.
{anchorTerm plusDesugar}`x + y`라고 쓰면 Lean은 이를 {anchorTerm plusDesugar}`HAdd.hAdd x y`로 해석한다.

{anchorName chapterIntro}`HAdd`를 일반적인 경우까지 이해하려면 {ref "out-params"}[이 장의 뒤쪽 절]에서 다룰 기능이 필요하다.
두 인수의 타입이 같을 때만 쓰는 더 간단한 타입 클래스 {anchorName AddPos}`Add`도 있다.
Lean 라이브러리는 양쪽 인수의 타입이 같은 {anchorName chapterIntro}`HAdd` 인스턴스를 찾을 때 {anchorName AddPos}`Add` 인스턴스를 찾아 쓸 수 있게 구성되어 있다.

{anchorTerm AddPos}`Add Pos` 인스턴스를 정의하면 {anchorTerm AddPos}`Pos` 값에도 보통의 덧셈 표기를 쓸 수 있다.

```anchor AddPos
instance : Add Pos where
  add := Pos.plus
```
```anchor betterFourteen
def fourteen : Pos := seven + seven
```

# 문자열로 변환하기
%%%
tag := "conversion-to-strings"
%%%

또 하나 유용한 내장 클래스는 {anchorName UglyToStringPos}`ToString`이다.
{anchorName UglyToStringPos}`ToString` 인스턴스는 특정 타입의 값을 문자열로 변환하는 표준적인 방법을 제공한다.
예를 들어 문자열 보간 안에 값을 넣으면 {anchorName UglyToStringPos}`ToString` 인스턴스를 쓴다. {ref "running-a-program"}[{anchorName readFile}`IO`를 처음 소개한 절]에서 사용한 함수 {anchorName printlnType}`IO.println`이 값을 어떻게 출력할지도 이 인스턴스가 정한다.

예를 들어 {anchorName Pos}`Pos`를 {anchorName readFile}`String`으로 바꿀 때 그 값의 내부 구조를 그대로 드러내는 방법이 있다.
함수 {anchorName posToStringStructure}`posToString`는 {anchorName posToStringStructure}`Bool` 인수를 받아 {anchorName posToStringStructure}`Pos.succ`가 쓰인 부분에 괄호를 붙일지 정한다. 최초 호출에서는 이 인수를 {anchorName CoeBoolProp}`true`로, 모든 재귀 호출에서는 {anchorName posToStringStructure}`false`로 지정한다.

```anchor posToStringStructure
def posToString (atTop : Bool) (p : Pos) : String :=
  let paren s := if atTop then s else "(" ++ s ++ ")"
  match p with
  | Pos.one => "Pos.one"
  | Pos.succ n => paren s!"Pos.succ {posToString false n}"
```
이 함수로 {anchorName UglyToStringPos}`ToString` 인스턴스를 작성하면

```anchor UglyToStringPos
instance : ToString Pos where
  toString := posToString true
```
구조가 잘 드러나기는 하지만 읽기에 부담스러울 만큼 긴 출력이 나온다.
```anchor sevenLong
#eval s!"There are {seven}"
```
```anchorInfo sevenLong
"There are Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ Pos.one)))))"
```

한편 모든 양수에는 그에 대응하는 {anchorTerm chapterIntro}`Nat` 값이 있다.
먼저 {anchorTerm chapterIntro}`Nat`으로 변환하고 {anchorTerm chapterIntro}`ToString Nat` 인스턴스(즉 {anchorTerm chapterIntro}`Nat`에 대한 {anchorName UglyToStringPos}`ToString`의 오버로딩)를 활용하면 훨씬 짧은 출력을 손쉽게 얻을 수 있다.

```anchor posToNat
def Pos.toNat : Pos → Nat
  | Pos.one => 1
  | Pos.succ n => n.toNat + 1
```
```anchor PosToStringNat
instance : ToString Pos where
  toString x := toString (x.toNat)
```
```anchor sevenShort
#eval s!"There are {seven}"
```
```anchorInfo sevenShort
"There are 7"
```
인스턴스를 둘 이상 정의하면 가장 최근에 정의한 것이 우선한다.
또 어떤 타입에 {anchorName UglyToStringPos}`ToString` 인스턴스가 있으면 {kw}`#eval`의 결과를 표시하는 데 그 인스턴스를 쓸 수 있다. 따라서 {anchorTerm sevenEvalStr}`#eval seven`의 출력은 {anchorInfo sevenEvalStr}`7`이다.

# 곱셈 오버로딩
%%%
tag := "overloaded-multiplication"
%%%

곱셈에는 {anchorName chapterIntro}`HAdd`처럼 두 인수의 타입이 달라도 되는 타입 클래스 {anchorName MulPPoint}`HMul`이 있다.
{anchorTerm plusDesugar}`x + y`를 {anchorTerm plusDesugar}[`HAdd.hAdd x y`]로 해석하듯이 {anchorTerm timesDesugar}`x * y`를 {anchorTerm timesDesugar}`HMul.hMul x y`로 해석한다.
흔히 쓰는 경우인 같은 타입의 두 값을 곱하는 연산에는 {anchorName PosMul}`Mul` 인스턴스면 충분하다.

{anchorTerm PosMul}`Mul` 인스턴스가 있으면 {anchorName PosMul}`Pos`에도 일반적인 곱셈 표기를 쓸 수 있다.

```anchor PosMul
def Pos.mul : Pos → Pos → Pos
  | Pos.one, k => k
  | Pos.succ n, k => n.mul k + k

instance : Mul Pos where
  mul := Pos.mul
```
이 인스턴스를 쓰면 곱셈이 예상대로 동작한다.
```anchor muls
#eval [seven * Pos.one,
       seven * seven,
       Pos.succ Pos.one * seven]
```
```anchorInfo muls
[7, 49, 14]
```

# 수 리터럴
%%%
tag := "literal-numbers"
%%%

양수를 적을 때마다 생성자를 길게 나열하기는 몹시 불편하다.
{anchorTerm chapterIntro}`Nat`을 {anchorName Pos}`Pos`로 변환하는 함수를 제공하는 방법도 있겠지만 단점이 있다.
첫째, {anchorName PosMul}`Pos`는 {anchorTerm nats}`0`을 나타낼 수 없으므로 이 함수는 입력 {anchorTerm chapterIntro}`Nat`을 그보다 큰 수로 바꾸거나 {anchorTerm PosStuff}`Option Pos`를 반환해야 한다.
어느 쪽도 사용자에게 그다지 편하지 않다.
둘째, 변환 함수를 명시적으로 호출해야 한다면 양수를 사용하는 프로그램을 작성하기가 {anchorTerm chapterIntro}`Nat`을 쓸 때보다 훨씬 번거로워진다.
정확한 타입을 선택하자니 편리한 API를 포기해야 한다면, 정확한 타입의 쓸모도 그만큼 줄어든다.

수 리터럴의 오버로딩에 쓰는 타입 클래스는 {anchorName Zero}`Zero`, {anchorName One}`One`, {anchorName OfNat}`OfNat` 세 가지다.
여러 타입에서 {anchorTerm nats}`0`으로 쓰기에 자연스러운 값이 있으므로 {anchorName Zero}`Zero` 클래스로 바로 그 값이 무엇인지 지정할 수 있다.
정의는 다음과 같다.

```anchor Zero
class Zero (α : Type) where
  zero : α
```
{anchorTerm nats}`0`은 양수가 아니므로 {anchorTerm PosStuff}`Zero Pos` 인스턴스는 없어야 한다.

마찬가지로 여러 타입에서 {anchorTerm nats}`1`로 쓰기에 자연스러운 값이 있다. {anchorName One}`One` 클래스로 이 값을 지정할 수 있다.
```anchor One
class One (α : Type) where
  one : α
```
{anchorTerm OnePos}`One Pos` 인스턴스는 자연스럽게 정의할 수 있다.
```anchor OnePos
instance : One Pos where
  one := Pos.one
```
이 인스턴스가 있으면 {anchorTerm OnePos}`Pos.one`을 {anchorTerm onePos}`1`로 쓸 수 있다.
```anchor onePos
#eval (1 : Pos)
```
```anchorInfo onePos
1
```

Lean은 {anchorName OfNat}`OfNat`이라는 타입 클래스로 자연수 리터럴을 해석한다.

```anchor OfNat
class OfNat (α : Type) (_ : Nat) where
  ofNat : α
```
이 클래스는 두 인수를 받는다. {anchorTerm OfNat}`α`는 자연수 표기를 오버로딩할 타입이고, 이름을 붙이지 않은 {anchorTerm chapterIntro}`Nat` 인수는 프로그램에 실제로 적힌 수다.
메서드 {anchorName OfNat}`ofNat`가 그 수 리터럴의 값을 제공한다.
클래스에 {anchorTerm chapterIntro}`Nat` 인수가 있으므로 수 표기가 의미 있는 값에 대해서만 인스턴스를 정의할 수 있다.

{anchorTerm OfNat}`OfNat`에서 보듯이 타입 클래스의 인수가 반드시 타입일 필요는 없다.
Lean에서는 타입도 일급 값이므로 함수에 인수로 전달할 수도 있고 {kw}`def`와 {kw}`abbrev`로 정의할 수도 있다. 이런 유연성 덕분에 다른 언어라면 타입만 허용할 법한 자리에도 일반 값을 인수로 전달할 수 있다.
따라서 특정 타입뿐 아니라 특정 값에 대해서도 연산을 오버로딩할 수 있다.
Lean 표준 라이브러리는 이 성질을 이용해 {anchorTerm ListSum}`OfNat α 0` 인스턴스가 있으면 {anchorTerm ListSumZ}`Zero α` 인스턴스를 얻고, 그 역방향으로도 얻을 수 있도록 했다.
마찬가지로 {anchorTerm OneExamples}`One α` 인스턴스가 있으면 {anchorTerm OneExamples}`OfNat α 1` 인스턴스를 얻을 수 있고, {anchorTerm OneExamples}`OfNat α 1` 인스턴스가 있으면 {anchorTerm OneExamples}`One α` 인스턴스를 얻을 수 있다.

4보다 작은 자연수만 나타내는 합 타입을 다음처럼 정의할 수 있다.

```anchor LT4
inductive LT4 where
  | zero
  | one
  | two
  | three
```
이 타입에 _아무_ 수 리터럴이나 허용하면 말이 되지 않지만, 4보다 작은 수를 허용하는 것은 자연스럽다.

```anchor LT4ofNat
instance : OfNat LT4 0 where
  ofNat := LT4.zero

instance : OfNat LT4 1 where
  ofNat := LT4.one

instance : OfNat LT4 2 where
  ofNat := LT4.two

instance : OfNat LT4 3 where
  ofNat := LT4.three
```
이 인스턴스들로 다음 예제를 실행할 수 있다.
```anchor LT4three
#eval (3 : LT4)
```
```anchorInfo LT4three
LT4.three
```
```anchor LT4zero
#eval (0 : LT4)
```
```anchorInfo LT4zero
LT4.zero
```
반면 범위 밖의 리터럴은 여전히 쓸 수 없다.
```anchor LT4four
#eval (4 : LT4)
```
```anchorError LT4four
failed to synthesize instance of type class
  OfNat LT4 4
numerals are polymorphic in Lean, but the numeral `4` cannot be used in a context where the expected type is
  LT4
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

{anchorName PosMul}`Pos`의 {anchorTerm OfNat}`OfNat` 인스턴스는 {anchorName PosStuff}`Nat.zero`를 제외한 _모든_ {anchorTerm chapterIntro}`Nat` 값에서 동작해야 한다.
달리 말하면 임의의 자연수 {anchorTerm posrec}`n`에 대해 {anchorTerm posrec}`n + 1`에서 동작해야 한다.
{anchorTerm posrec}`α` 같은 이름을 함수에 쓰면 Lean이 자동으로 암시적 인수를 도입하고 채워 주듯이, 인스턴스에도 자동으로 암시적 인수를 도입할 수 있다.
다음 인스턴스에서 인수 {anchorTerm OfNatPos}`n`은 임의의 {anchorTerm chapterIntro}`Nat` 값이고, 그 값보다 1만큼 큰 {anchorTerm chapterIntro}`Nat` 값에 인스턴스를 정의한다.

```anchor OfNatPos
instance : OfNat Pos (n + 1) where
  ofNat :=
    let rec natPlusOne : Nat → Pos
      | 0 => Pos.one
      | k + 1 => Pos.succ (natPlusOne k)
    natPlusOne n
```
{anchorTerm OfNatPos}`n`은 사용자가 적은 수보다 1만큼 작은 {anchorTerm chapterIntro}`Nat` 값이므로, 보조 함수 {anchorName OfNatPos}`natPlusOne`는 인수보다 1만큼 큰 {anchorName OfNatPos}`Pos` 값을 반환한다.
이제 자연수 리터럴로 양수를 적을 수 있고 0은 여전히 쓸 수 없다.

```anchor eight
def eight : Pos := 8
```
```anchor zeroBad
def zero : Pos := 0
```
```anchorError zeroBad
failed to synthesize instance of type class
  OfNat Pos 0
numerals are polymorphic in Lean, but the numeral `0` cannot be used in a context where the expected type is
  Pos
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

# 연습문제
%%%
tag := "positive-numbers-exercises"
%%%

## 양수를 다르게 표현하기
%%%
tag := "positive-numbers-another-representation"
%%%

양수를 표현하는 다른 방법은 어떤 {anchorTerm chapterIntro}`Nat` 값의 후속자로 나타내는 것이다.
{anchorName PosStuff}`Pos`의 정의를 생성자 이름이 {anchorName AltPos}`succ`이고 {anchorTerm chapterIntro}`Nat` 값을 하나 담는 구조체로 바꾸어라.

```anchor AltPos
structure Pos where
  succ ::
  pred : Nat
```
이 버전의 {anchorName AltPos}`Pos`를 편리하게 사용할 수 있도록 {moduleName}`Add`, {moduleName}`Mul`, {anchorName UglyToStringPos}`ToString`, {moduleName}`OfNat` 인스턴스를 정의하라.

## 짝수
%%%
tag := "even-numbers-ex"
%%%

짝수만 나타내는 데이터 타입을 정의하라. 편리하게 쓸 수 있도록 {moduleName}`Add`, {moduleName}`Mul`, {anchorName UglyToStringPos}`ToString` 인스턴스를 정의하라.
{moduleName}`OfNat`에는 {ref "tc-polymorphism"}[다음 절]에서 소개할 기능이 필요하다.

## HTTP 요청
%%%
tag := "http-request-ex"
%%%

HTTP 요청의 시작 부분에는 {lit}`GET`이나 {lit}`POST` 같은 HTTP 메서드와 URI, HTTP 버전이 들어 있다.
관심 있는 HTTP 메서드 몇 가지를 골라 귀납적 타입으로 표현하고, HTTP 응답을 나타내는 구조체를 정의하라.
디버깅할 때 응답을 확인할 수 있도록 {anchorName UglyToStringPos}`ToString` 인스턴스를 제공하라.
타입 클래스로 각 HTTP 메서드에 서로 다른 {moduleName}`IO` 작업을 연결하라. 각 메서드를 호출하고 결과를 출력해 테스트하는 {moduleName}`IO` 작업도 작성하라.
