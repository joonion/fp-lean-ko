module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "강제 변환" =>
%%%
file := "Coercions"
tag := "coercions"
%%%


수학에서는 같은 기호라도 문맥에 따라 한 대상의 서로 다른 측면을 가리키는 일이 흔하다.
예를 들어 집합이 필요한 자리에 환이 나오면 그 환의 바탕 집합을 뜻한다고 이해한다.
프로그래밍 언어에서도 한 타입의 값을 다른 타입의 값으로 자동 변환하는 규칙을 흔히 볼 수 있다.
Java에서는 {java}`byte`가 자동으로 {java}`int`로 승격될 수 있고, Kotlin에서는 널 허용 타입이 필요한 자리에 같은 타입의 널을 허용하지 않는 값을 쓸 수 있다.

Lean에서는 {termAnchor "--tech-term-coercions"}[]{deftech (key := "coercion")}[*강제 변환*](coercion)으로 두 경우를 모두 처리한다.
주어진 식의 타입이 그 자리의 기대 타입과 다르면 Lean은 타입 오류를 보고하기 전에 먼저 강제 변환을 시도한다.
Java, C, Kotlin과 달리 Lean에서는 타입 클래스의 인스턴스를 정의해 강제 변환을 추가할 수 있다.

# 문자열과 경로
%%%
tag := "string-path-coercion"
%%%

{ref "handling-input"}[{lit}`feline` 소스 코드]에서는 익명 생성자 구문으로 {moduleName}`String`을 {moduleName}`FilePath`로 바꾸었다.
사실 이 변환을 직접 적을 필요는 없었다. Lean에는 {moduleName}`String`에서 {moduleName}`FilePath`로 가는 강제 변환이 정의되어 있어 경로가 필요한 자리에 문자열을 쓸 수 있다.
{anchorTerm readFile}`IO.FS.readFile`의 타입이 {anchorTerm readFile}`System.FilePath → IO String`인데도 Lean은 다음 코드를 받아들인다.

```anchor fileDumper
def fileDumper : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "Which file? "
  stdout.flush
  let f := (← stdin.getLine).trimAscii.copy
  stdout.putStrLn s!"'The file {f}' contains:"
  stdout.putStrLn (← IO.FS.readFile f)
```
{moduleName}`String.trimAscii`는 문자열 양 끝의 공백을 제거한 {tech (key := "string slice")}[문자열 슬라이스]를 반환한다. 이 값을 {moduleName}`String.Slice.copy`로 다시 문자열로 바꾼다.
{anchorName fileDumper}`fileDumper`의 마지막 줄에서는 {moduleName}`String`에서 {moduleName}`FilePath`로 가는 강제 변환이 {anchorName fileDumper}`f`를 자동으로 바꾸어 주므로 {lit}`IO.FS.readFile ⟨f⟩`라고 쓸 필요가 없다.

# 양수
%%%
tag := "positive-number-coercion"
%%%

모든 양수에는 그에 대응하는 자연수가 있다.
앞에서 정의한 {anchorName posToNat}`Pos.toNat`은 {moduleName}`Pos` 값을 대응하는 {moduleName}`Nat` 값으로 바꾼다.

```anchor posToNat
def Pos.toNat : Pos → Nat
  | Pos.one => 1
  | Pos.succ n => n.toNat + 1
```
{anchorName drop}`List.drop`의 타입은 {anchorTerm drop}`{α : Type} → Nat → List α → List α`이며 리스트의 앞부분을 제거한다.
그런데 {moduleName}`Pos` 값을 {anchorName drop}`List.drop`에 전달하면 타입 오류가 난다.
```anchorTerm dropPos
[1, 2, 3, 4].drop (2 : Pos)
```
```anchorError dropPos
Application type mismatch: The argument
  2
has type
  Pos
but is expected to have type
  Nat
in the application
  List.drop 2
```
{anchorName drop}`List.drop`을 정의한 사람이 이 함수를 타입 클래스의 메서드로 만들지 않았으므로 새 인스턴스를 정의해 동작을 바꿀 수는 없다.

:::paragraph
{moduleName}`Coe` 타입 클래스는 한 타입에서 다른 타입으로 가는 강제 변환을 오버로딩하는 방법을 기술한다.

```anchor Coe
class Coe (α : Type) (β : Type) where
  coe : α → β
```
{anchorTerm CoePosNat}`Coe Pos Nat` 인스턴스만 있으면 앞의 코드가 동작한다.

```anchor CoePosNat
instance : Coe Pos Nat where
  coe x := x.toNat
```
```anchor dropPosCoe
#eval [1, 2, 3, 4].drop (2 : Pos)
```
```anchorInfo dropPosCoe
[3, 4]
```
{kw}`#check`로 확인하면 내부에서 이루어진 인스턴스 탐색의 결과가 보인다.
```anchor checkDropPosCoe
#check [1, 2, 3, 4].drop (2 : Pos)
```
```anchorInfo checkDropPosCoe
List.drop (Pos.toNat 2) [1, 2, 3, 4] : List Nat
```
:::

# 강제 변환 연결하기
%%%
tag := "chaining-coercions"
%%%

Lean은 강제 변환을 찾을 때 여러 작은 변환을 잇는 방법도 시도한다.
예를 들어 {anchorName chapterIntro}`Nat`에서 {anchorName chapterIntro}`Int`로 가는 강제 변환이 이미 있다.
그 인스턴스와 {anchorTerm CoePosNat}`Coe Pos Nat` 인스턴스를 조합할 수 있으므로 다음 코드가 동작한다.

```anchor posInt
def oneInt : Int := Pos.one
```
이 정의에서는 {anchorTerm CoePosNat}`Pos`에서 {anchorTerm CoePosNat}`Nat`으로, 이어서 {anchorTerm CoePosNat}`Nat`에서 {anchorTerm chapterIntro}`Int`로 두 번 강제 변환한다.

강제 변환이 순환하더라도 Lean 컴파일러는 탐색을 끝없이 반복하지 않는다.
예를 들어 두 타입 {anchorName CoercionCycle}`A`와 {anchorName CoercionCycle}`B` 사이에 양방향 변환이 있으면 그 변환들을 이용해 다음처럼 경로를 찾을 수 있다.

```anchor CoercionCycle
inductive A where
  | a

inductive B where
  | b

instance : Coe A B where
  coe _ := B.b

instance : Coe B A where
  coe _ := A.a

instance : Coe Unit A where
  coe _ := A.a

def coercedToB : B := ()
```
{anchorTerm CoercionCycle}`()`는 생성자 {anchorName chapterIntro}`Unit.unit`의 축약 표기임을 기억하자.
{anchorTerm ReprB}`deriving instance Repr for B`로 {anchorTerm ReprBTm}`Repr B` 인스턴스를 자동 생성한 뒤 다음을 실행하면
```anchor coercedToBEval
#eval coercedToB
```
이런 결과가 나온다.
```anchorInfo coercedToBEval
B.b
```

:::paragraph
{anchorName CoeOption}`Option`은 C#이나 Kotlin의 널 허용 타입과 비슷하게 쓸 수 있다. 생성자 {anchorName NEListGetHuh}`none`은 값이 없음을 나타낸다.
Lean 표준 라이브러리에는 임의의 타입 {anchorName CoeOption}`α`에서 {anchorTerm CoeOption}`Option α`으로 가는 강제 변환이 있다. 값을 {anchorName CoeOption}`some`으로 감싸는 변환이다.
따라서 {anchorName CoeOption}`some`을 생략할 수 있어 널 허용 타입을 쓰는 방식과 한층 비슷해진다.
예를 들어 리스트의 마지막 원소를 찾는 함수 {anchorName lastHuh}`List.last?`에서는 반환할 값 {anchorName lastHuh}`x` 주위에 {anchorName CoeOption}`some`을 적지 않아도 된다.

```anchor lastHuh
def List.last? : List α → Option α
  | [] => none
  | [x] => x
  | _ :: x :: xs => last? (x :: xs)
```
인스턴스 탐색이 강제 변환을 찾아 {anchorName Coe}`coe` 호출을 삽입하고, 이 함수가 인수를 {anchorName CoeOption}`some`으로 감싼다.
이런 변환은 연결할 수 있으므로 {anchorName CoeOption}`Option`이 여러 겹이어도 {anchorName CoeOption}`some` 생성자를 여러 번 적지 않아도 된다.

```anchor perhapsPerhapsPerhaps
def perhapsPerhapsPerhaps : Option (Option (Option String)) :=
  "Please don't tell me"
```
:::

:::paragraph
강제 변환이 자동으로 일어나는 것은 Lean이 추론한 타입과 프로그램의 나머지 부분에서 요구하는 타입이 서로 다를 때뿐이다.
다른 종류의 오류에는 강제 변환을 시도하지 않는다. 예를 들어 인스턴스를 찾을 수 없는 경우가 그렇다.
```anchor ofNatBeforeCoe
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  392
```
```anchorError ofNatBeforeCoe
failed to synthesize instance of type class
  OfNat (Option (Option (Option Nat))) 392
numerals are polymorphic in Lean, but the numeral `392` cannot be used in a context where the expected type is
  Option (Option (Option Nat))
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
:::

:::paragraph
이 경우에는 {moduleName}`OfNat`에 사용할 타입을 직접 알려 주면 된다.

```anchor perhapsPerhapsPerhapsNat
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  (392 : Nat)
```
또 위쪽 화살표를 써서 강제 변환을 직접 삽입할 수도 있다.

```anchor perhapsPerhapsPerhapsNatUp
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  ↑(392 : Nat)
```
이 방법으로 Lean이 원하는 인스턴스를 찾도록 할 수 있다. 프로그래머의 의도가 더 분명해지기도 한다.
:::

# 비어 있지 않은 리스트와 의존적 강제 변환
%%%
tag := "CoeDep"
%%%

{anchorName chapterIntro}`α`의 각 값을 {anchorName chapterIntro}`β`의 값으로 나타낼 수 있을 때 {anchorTerm chapterIntro}`Coe α β` 인스턴스를 정의하는 것이 자연스럽다.
{moduleName}`Int`에는 모든 자연수가 들어 있으므로 {moduleName}`Nat`에서 {moduleName}`Int`로 가는 강제 변환은 자연스럽다. 반면 {moduleName}`Nat`에는 음수가 없으므로 {moduleName}`Int`에서 {moduleName}`Nat`으로 가는 강제 변환을 정의하는 것은 적절하지 않다.
마찬가지로 {moduleName}`List`는 비어 있지 않은 리스트를 모두 표현할 수 있다. 따라서 비어 있지 않은 리스트를 일반 리스트로 강제 변환하는 것은 자연스럽다.

```anchor CoeNEList
instance : Coe (NonEmptyList α) (List α) where
  coe
    | { head := x, tail := xs } => x :: xs
```
덕분에 비어 있지 않은 리스트에도 {moduleName}`List` API 전체를 쓸 수 있다.

반대로 {anchorTerm coeNope}`Coe (List α) (NonEmptyList α)` 인스턴스를 만들 수는 없다. 빈 리스트에 대응하는 비어 있지 않은 리스트가 없기 때문이다.
이 제약은 *의존적 강제 변환*(dependent coercion)이라는 또 다른 방식으로 우회할 수 있다.
한 타입에서 다른 타입으로 변환할 수 있는지가 실제로 변환할 값에 따라 달라질 때 쓴다.
{anchorName OfNat}`OfNat` 타입 클래스가 오버로딩할 특정 {moduleName}`Nat` 값을 매개변수로 받듯이 의존적 강제 변환도 변환할 값 자체를 매개변수로 받는다.

```anchor CoeDep
class CoeDep (α : Type) (x : α) (β : Type) where
  coe : β
```
따라서 값에 타입 클래스 제약을 더하거나 생성자를 직접 적어서 원하는 값만 고를 수 있다.
예를 들어 실제로 비어 있지 않은 {moduleName}`List` 값은 모두 {moduleName}`NonEmptyList`로 강제 변환할 수 있다.

```anchor CoeDepListNEList
instance : CoeDep (List α) (x :: xs) (NonEmptyList α) where
  coe := { head := x, tail := xs }
```

# 타입으로 강제 변환하기
%%%
tag := "CoeSort"
%%%

수학에서는 집합에 부가적인 구조를 갖춘 개념을 흔히 다룬다.
예를 들어 *모노이드*(monoid)는 집합 $`S`, 그 집합 $`S`의 원소 $`s`, 그리고 $`S` 위의 결합법칙을 만족하는 이항 연산으로 이루어진다. 이때 $`s`는 연산의 왼쪽과 오른쪽 모두에서 항등원이어야 한다.
$`S`를 모노이드의 *바탕 집합*(carrier set)이라고 한다.
자연수 집합에 0과 덧셈을 갖추면 모노이드가 된다. 덧셈은 결합법칙을 만족하고 어느 수에 0을 더해도 그 수가 그대로 나오기 때문이다.
마찬가지로 자연수 집합에 1과 곱셈을 갖추어도 모노이드가 된다.
모노이드는 함수형 프로그래밍에도 널리 쓰인다. 리스트와 빈 리스트, 이어 붙이기 연산자가 모노이드를 이루며, 문자열과 빈 문자열, 문자열 이어 붙이기도 모노이드를 이룬다.

```anchor Monoid
structure Monoid where
  Carrier : Type
  neutral : Carrier
  op : Carrier → Carrier → Carrier

def natMulMonoid : Monoid :=
  { Carrier := Nat, neutral := 1, op := (· * ·) }

def natAddMonoid : Monoid :=
  { Carrier := Nat, neutral := 0, op := (· + ·) }

def stringMonoid : Monoid :=
  { Carrier := String, neutral := "", op := String.append }

def listMonoid (α : Type) : Monoid :=
  { Carrier := List α, neutral := [], op := List.append }
```
모노이드가 있으면 리스트를 한 번만 순회하면서 각 원소를 바탕 집합의 원소로 바꾸고 모노이드 연산으로 결합하는 {anchorName firstFoldMap}`foldMap` 함수를 작성할 수 있다.
모노이드에는 항등원이 있으므로 빈 리스트에서 반환할 결과가 자연스럽게 정해진다. 또 연산이 결합법칙을 만족하므로 함수를 쓰는 쪽에서는 재귀 함수가 원소를 왼쪽부터 결합하는지 오른쪽부터 결합하는지 신경 쓸 필요가 없다.

```anchor firstFoldMap
def foldMap (M : Monoid) (f : α → M.Carrier) (xs : List α) : M.Carrier :=
  let rec go (soFar : M.Carrier) : List α → M.Carrier
    | [] => soFar
    | y :: ys => go (M.op soFar (f y)) ys
  go M.neutral xs
```

모노이드는 세 가지 정보로 이루어져 있지만, 바탕 집합을 가리킬 때도 흔히 모노이드의 이름만 쓴다.
“_A_를 모노이드라 하고 _x_와 _y_를 그 바탕 집합의 원소라 하자”를 줄여서 “_A_를 모노이드라 하고 _x_와 _y_를 _A_의 원소라 하자”라고 쓰는 식이다.
Lean에서도 모노이드를 바탕 집합으로 바꾸는 새로운 종류의 강제 변환을 정의하면 이 관례를 표현할 수 있다.

{anchorName CoeMonoid}`CoeSort` 클래스는 변환의 목표가 반드시 _소트_(sort), 즉 {anchorTerm chapterIntro}`Type`이나 {anchorTerm chapterIntro}`Prop`여야 한다는 점을 빼면 {anchorName CoePosNat}`Coe`와 같다.
Lean에서 소트는 다른 타입을 분류하는 타입을 가리킨다. {anchorTerm Coe}`Type`는 데이터를 분류하는 타입들을 분류하고, {anchorTerm chapterIntro}`Prop`은 명제들을 분류한다. 명제는 그 명제가 참이라는 증거를 분류한다.
타입 불일치가 있을 때 {anchorName CoePosNat}`Coe`를 확인하듯이 소트가 필요한 자리에 다른 값이 오면 {anchorName CoeMonoid}`CoeSort`를 쓴다.

모노이드에서 그 바탕 집합으로 가는 강제 변환은 바탕 집합을 꺼내기만 하면 된다.

```anchor CoeMonoid
instance : CoeSort Monoid Type where
  coe m := m.Carrier
```
이 변환 덕분에 타입 시그니처가 한결 간결해진다.

```anchor foldMap
def foldMap (M : Monoid) (f : α → M) (xs : List α) : M :=
  let rec go (soFar : M) : List α → M
    | [] => soFar
    | y :: ys => go (M.op soFar (f y)) ys
  go M.neutral xs
```

{anchorName types}`Bool`과 {anchorTerm chapterIntro}`Prop` 사이의 간극을 메우는 데도 {anchorName CoeMonoid}`CoeSort`가 유용하다.
{ref "equality-and-ordering"}[동등성과 순서 절]에서 보았듯이 Lean의 {kw}`if` 식이 조건으로 요구하는 것은 {anchorName types}`Bool` 값이 아니라 결정 가능한 명제다.
하지만 프로그램에서는 흔히 불리언 값에 따라 분기해야 한다.
두 종류의 {kw}`if` 식을 두는 대신 Lean 표준 라이브러리는 {anchorName types}`Bool` 값을 ‘이 {anchorName types}`Bool` 값이 {anchorName types}`true`와 같다’는 명제로 강제 변환한다.

```anchor CoeBoolProp
instance : CoeSort Bool Prop where
  coe b := b = true
```
여기서 목표 소트는 {anchorTerm chapterIntro}`Type`이 아니라 {anchorTerm chapterIntro}`Prop`이다.

# 함수로 강제 변환하기
%%%
tag := "CoeFun"
%%%

프로그래밍에서 자주 접하는 데이터 타입 중에는 함수와 그 함수에 대한 부가 정보를 함께 담은 것이 많다.
예를 들어 로그에 표시할 이름이나 설정 데이터를 함수와 함께 저장할 수 있다.
또한 같은 연산을 여러 방식으로 구현할 수 있고 타입 클래스가 허용하는 것보다 더 직접적으로 구현을 선택해야 할 때는 {anchorName Monoid}`Monoid` 예제처럼 구조체의 필드에 타입을 넣는 것도 적절하다.
예를 들어 다른 애플리케이션이 특정한 형식을 요구하면 JSON 직렬화기가 내보내는 값의 세부 형식까지 중요하다.
때로는 설정 데이터만으로 함수 자체를 만들 수도 있다.

{anchorName CoeFun}`CoeFun` 타입 클래스를 쓰면 함수 타입이 아닌 값을 함수로 바꿀 수 있다.
{anchorName CoeFun}`CoeFun`은 매개변수를 두 개 받는다. 첫째는 함수로 바꿀 값의 타입이고, 둘째는 정확히 어떤 함수 타입으로 바꿀지 정하는 출력 매개변수다.

```anchor CoeFun
class CoeFun (α : Type) (makeFunctionType : outParam (α → Type)) where
  coe : (x : α) → makeFunctionType x
```
두 번째 매개변수 자체가 타입을 계산하는 함수다.
Lean에서 타입은 일급 값이므로 다른 값처럼 함수에 전달하거나 함수에서 반환할 수 있다.

예를 들어 인수에 일정한 수를 더하는 함수는 실제 함수를 정의하는 대신 더할 양을 구조체로 감싸서 나타낼 수 있다.

```anchor Adder
structure Adder where
  howMuch : Nat
```
인수에 5를 더하는 함수라면 {anchorName Adder}`howMuch` 필드에 {anchorTerm add5}`5`가 들어간다.

```anchor add5
def add5 : Adder := ⟨5⟩
```
이 {anchorName Adder}`Adder` 타입은 함수가 아니므로 그 값을 인수에 적용하면 오류가 난다.
```anchor add5notfun
#eval add5 3
```
```anchorError add5notfun
Function expected at
  add5
but this term has type
  Adder

Note: Expected a function because this term is being applied to the argument
  3
```
{anchorName CoeFunAdder}`CoeFun` 인스턴스를 정의하면 Lean이 이 덧셈기 값을 {anchorTerm CoeFunAdder}`Nat → Nat` 타입의 함수로 바꾼다.

```anchor CoeFunAdder
instance : CoeFun Adder (fun _ => Nat → Nat) where
  coe a := (· + a.howMuch)
```
```anchor add53
#eval add5 3
```
```anchorInfo add53
8
```
모든 {anchorName CoeFunAdder}`Adder` 값을 똑같이 {anchorTerm CoeFunAdder}`Nat → Nat` 타입의 함수로 바꾸어야 하므로 {anchorName CoeFunAdder}`CoeFun`의 두 번째 매개변수에 전달한 함수는 인수를 무시했다.

:::paragraph
값 자체를 보아야 알맞은 함수 타입을 정할 수 있다면 {anchorName CoeFunAdder}`CoeFun`의 두 번째 매개변수로 전달한 함수가 인수를 실제로 사용한다.
예를 들어 JSON 값을 다음과 같이 표현한다고 하자.

```anchor JSON
inductive JSON where
  | true : JSON
  | false : JSON
  | null : JSON
  | string : String → JSON
  | number : Float → JSON
  | object : List (String × JSON) → JSON
  | array : List JSON → JSON
```
그러면 JSON 직렬화기는 직렬화할 수 있는 값의 타입과 직렬화 코드 자체를 함께 담은 구조체다.

```anchor Serializer
structure Serializer where
  Contents : Type
  serialize : Contents → JSON
```
문자열용 직렬화기는 주어진 문자열을 {anchorName StrSer}`JSON.string` 생성자로 감싸기만 하면 된다.

```anchor StrSer
def Str : Serializer :=
  { Contents := String,
    serialize := JSON.string
  }
```
:::

:::paragraph
JSON 직렬화기를 인수를 직렬화하는 함수로 취급하려면 구조체 안에서 직렬화할 데이터의 타입을 꺼내 와야 한다.

```anchor CoeFunSer
instance : CoeFun Serializer (fun s => s.Contents → JSON) where
  coe s := s.serialize
```
이 인스턴스가 있으면 직렬화기를 인수에 곧바로 적용할 수 있다.

```anchor buildResponse
def buildResponse (title : String) (R : Serializer)
    (record : R.Contents) : JSON :=
  JSON.object [
    ("title", JSON.string title),
    ("status", JSON.number 200),
    ("record", R record)
  ]
```
{anchorName buildResponseOut}`buildResponse`에도 직렬화기를 그대로 전달할 수 있다.
```anchor buildResponseOut
#eval buildResponse "Functional Programming in Lean" Str "Programming is fun!"
```
```anchorInfo buildResponseOut
JSON.object
  [("title", JSON.string "Functional Programming in Lean"),
   ("status", JSON.number 200.000000),
   ("record", JSON.string "Programming is fun!")]
```
:::

## 잠깐 살펴보기: JSON을 문자열로 표현하기
%%%
tag := "json-string"
%%%

Lean 객체로 표현한 JSON은 내용을 파악하기가 다소 어렵다. 직렬화한 응답이 예상대로인지 확인하려면 {anchorName JSON}`JSON`을 {anchorName dropDecimals}`String`으로 바꾸는 간단한 변환기를 작성해 두면 편리하다.
먼저 수를 표시하는 방식을 간결하게 만들어 보자.
{anchorName JSON}`JSON`에서는 정수와 부동소수점 수를 구별하지 않으므로 여기서는 둘 다 {anchorName JSON}`Float` 타입으로 나타낸다.
Lean의 {anchorName chapterIntro}`Float.toString`은 소수부 끝에 0을 여러 개 붙인다.
```anchor fiveZeros
#eval (5 : Float).toString
```
```anchorInfo fiveZeros
"5.000000"
```
표시를 다듬으려면 소수부 끝의 0을 모두 제거하고, 끝에 소수점만 남았다면 그것도 제거하는 작은 함수를 작성하면 된다.

```anchor dropDecimals
def dropDecimals (numString : String) : String :=
  if numString.contains '.' then
    let noTrailingZeros := numString.dropEndWhile (· == '0')
    (noTrailingZeros.dropEndWhile (· == '.')).copy
  else numString
```
이 정의로 {anchorTerm dropDecimalExample}`dropDecimals (5 : Float).toString`을 평가하면 {anchorTerm dropDecimalExample}`5`, {anchorTerm dropDecimalExample2}`dropDecimals (5.2 : Float).toString`를 평가하면 {anchorTerm dropDecimalExample2}`5.2`이 나온다.

다음 단계는 리스트의 문자열 사이에 구분자를 넣어 이어 붙이는 보조 함수를 정의하는 것이다.

```anchor Stringseparate
def String.separate (sep : String) (strings : List String) : String :=
  match strings with
  | [] => ""
  | x :: xs => String.join (x :: xs.map (sep ++ ·))
```
이 함수는 JSON 배열과 객체의 원소 사이를 쉼표로 구분할 때 유용하다.
{anchorTerm sep2ex}`", ".separate ["1", "2"]`의 값은 {anchorInfo sep2ex}`"1, 2"`, {anchorTerm sep1ex}`", ".separate ["1"]`의 값은 {anchorInfo sep1ex}`"1"`, {anchorTerm sep0ex}`", ".separate []`의 값은 {anchorInfo sep0ex}`""`다.
Lean 표준 라이브러리에서는 이 함수를 {anchorName chapterIntro}`String.intercalate`이라고 한다.

마지막으로 JSON 문자열의 특수 문자를 이스케이프하는 절차가 필요하다. 그래야 {anchorTerm chapterIntro}`"Hello!"`를 담은 Lean 문자열을 {anchorTerm escapeQuotes}`"\"Hello!\""`로 출력할 수 있다.
다행히 Lean 컴파일러에는 JSON 문자열을 이스케이프하는 {anchorName escapeQuotes}`Lean.Json.escape` 함수가 이미 있다.
이 함수를 쓰려면 파일 맨 앞에 {lit}`import Lean`을 추가한다.

{anchorName JSONasString}`JSON` 값에서 문자열을 만드는 함수는 Lean이 종료한다는 사실을 알아보지 못하므로 {kw}`partial`로 선언한다.
{anchorName JSONasString}`asString`의 재귀 호출이 {anchorName chapterIntro}`List.map`으로 적용하는 함수 안에 들어 있다. 재귀 구조가 복잡해서 Lean은 실제로 더 작은 값을 대상으로 재귀 호출한다는 점을 알아내지 못한다.
이 과정을 수학적으로 따질 필요 없이 JSON 문자열만 생성하면 되는 애플리케이션이라면, 이 함수를 {kw}`partial`로 선언해도 대개 문제가 되지 않는다.

```anchor JSONasString
partial def JSON.asString (val : JSON) : String :=
  match val with
  | true => "true"
  | false => "false"
  | null => "null"
  | string s => "\"" ++ Lean.Json.escape s ++ "\""
  | number n => dropDecimals n.toString
  | object members =>
    let memberToString mem :=
      "\"" ++ Lean.Json.escape mem.fst ++ "\": " ++ asString mem.snd
    "{" ++ ", ".separate (members.map memberToString) ++ "}"
  | array elements =>
    "[" ++ ", ".separate (elements.map asString) ++ "]"
```
이 정의를 쓰면 직렬화한 출력을 읽기가 한결 쉽다.
```anchor buildResponseStr
#eval (buildResponse "Functional Programming in Lean" Str "Programming is fun!").asString
```
```anchorInfo buildResponseStr
"{\"title\": \"Functional Programming in Lean\", \"status\": 200, \"record\": \"Programming is fun!\"}"
```


# 마주칠 수 있는 메시지
%%%
tag := "coercion-messages"
%%%

자연수 리터럴은 {anchorName OfNat}`OfNat` 타입 클래스로 오버로딩한다.
강제 변환은 타입이 일치하지 않을 때 작동한다. 따라서 어떤 타입에 {anchorName OfNat}`OfNat` 인스턴스가 빠졌다고 해서 {moduleName}`Nat`에서 그 타입으로 가는 강제 변환이 적용되지는 않는다.
```anchor ofNatBeforeCoe
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  392
```
```anchorError ofNatBeforeCoe
failed to synthesize instance of type class
  OfNat (Option (Option (Option Nat))) 392
numerals are polymorphic in Lean, but the numeral `392` cannot be used in a context where the expected type is
  Option (Option (Option Nat))
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

# 설계할 때 고려할 점
%%%
tag := "coercion-design-considerations"
%%%

강제 변환은 강력한 도구인 만큼 신중히 써야 한다.
잘 활용하면 모델링하는 분야의 일상적인 관례를 API에 자연스럽게 반영할 수 있다.
덕분에 변환 함수를 일일이 호출하는 번잡한 코드를 명료한 프로그램으로 바꿀 수도 있다.
Abelson과 Sussman은 _Structure and Interpretation of Computer Programs_(MIT Press, 1996) 서문에 이렇게 썼다.

> 프로그램은 사람이 읽도록 작성해야 한다. 기계가 실행하는 것은 부차적인 일이다.

강제 변환을 잘 쓰면 해당 분야의 전문가와 소통하는 기반이 될 만큼 읽기 쉬운 코드를 작성할 수 있다.
다만 강제 변환에 많이 의존하는 API에는 중요한 제약도 있다. 자신의 라이브러리에 강제 변환을 도입하기 전에 이런 제약을 충분히 고려하라.

첫째, 강제 변환 타입 클래스에는 출력 매개변수가 없으므로 Lean이 관련 타입을 모두 알아낼 만큼 타입 정보가 있는 문맥에서만 변환이 일어난다.
그래서 함수의 반환 타입을 명시했느냐에 따라 강제 변환이 성공하기도 하고 타입 오류가 나기도 한다.
예를 들어 비어 있지 않은 리스트를 일반 리스트로 바꾸는 변환 덕분에 다음 프로그램이 동작한다.

```anchor lastSpiderA
def lastSpider : Option String :=
  List.getLast? idahoSpiders
```
반면 타입 명시를 생략하면 결과 타입을 알 수 없어 Lean이 강제 변환을 찾지 못한다.
```anchor lastSpiderB
def lastSpider :=
  List.getLast? idahoSpiders
```
```anchorError lastSpiderB
Application type mismatch: The argument
  idahoSpiders
has type
  NonEmptyList String
but is expected to have type
  List ?m.3
in the application
  List.getLast? idahoSpiders
```
더 일반적으로 어떤 이유로 강제 변환이 적용되지 않으면 사용자는 원래의 타입 오류를 보게 된다. 그래서 연결된 강제 변환의 어디에서 문제가 생겼는지 찾기 어려울 수 있다.

마지막으로 필드 접근용 점 표기법에는 강제 변환이 적용되지 않는다.
따라서 변환이 필요한 식과 필요 없는 식에는 여전히 중요한 차이가 있고 API 사용자에게도 이 차이가 드러난다.
