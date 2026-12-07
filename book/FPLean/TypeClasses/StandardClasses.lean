module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "표준 타입 클래스" =>
%%%
file := "Standard-Classes"
tag := "standard-classes"
%%%


이 절에서는 Lean에서 타입 클래스로 오버로딩할 수 있는 연산자와 함수를 살펴본다.
각 연산자나 함수는 타입 클래스의 메서드 하나에 대응한다.
C++와 달리 Lean의 중위 연산자는 이름 있는 함수의 축약 표기다. 따라서 새 타입에 맞게 오버로딩할 때는 연산자 기호 자체가 아니라 {moduleName}`HAdd.hAdd`처럼 그 기호가 가리키는 이름을 쓴다.

# 산술 연산
%%%
tag := "arithmetic-classes"
%%%

대부분의 산술 연산자에는 두 인수의 타입이 달라도 되는 이종 연산이 있다. 결과 식의 타입은 출력 매개변수가 정한다.
각 이종 연산자에는 그에 대응하는 동종 연산자가 있다. 이름에서 {lit}`h`를 빼면 된다. 예를 들어 {moduleName}`HAdd.hAdd`에 대응하는 이름은 {moduleName}`Add.add`다.
오버로딩된 산술 연산자는 다음과 같다.

:::table +header

*
 -  식
 -  풀어 쓴 식
 -  클래스 이름
*
 -  {anchorTerm plusDesugar}`x + y`
 -  {anchorTerm plusDesugar}`HAdd.hAdd x y`
 -  {moduleName}`HAdd`
*
 -  {anchorTerm minusDesugar}`x - y`
 -  {anchorTerm minusDesugar}`HSub.hSub x y`
 -  {moduleName}`HSub`
*
 -  {anchorTerm timesDesugar}`x * y`
 -  {anchorTerm timesDesugar}`HMul.hMul x y`
 -  {moduleName}`HMul`
*
 -  {anchorTerm divDesugar}`x / y`
 -  {anchorTerm divDesugar}`HDiv.hDiv x y`
 -  {moduleName}`HDiv`
*
 -  {anchorTerm modDesugar}`x % y`
 -  {anchorTerm modDesugar}`HMod.hMod x y`
 -  {moduleName}`HMod`
*
 -  {anchorTerm powDesugar}`x ^ y`
 -  {anchorTerm powDesugar}`HPow.hPow x y`
 -  {moduleName}`HPow`
*
 -  {anchorTerm negDesugar}`- x`
 -  {anchorTerm negDesugar}`Neg.neg x`
 -  {moduleName}`Neg`


:::

# 비트 연산자
%%%
tag := "bitwise-classes"
%%%

Lean의 여러 표준 비트 연산자도 타입 클래스로 오버로딩한다.
{anchorTerm UInt8}`UInt8`, {anchorTerm UInt16}`UInt16`, {anchorTerm UInt32}`UInt32`, {anchorTerm UInt64}`UInt64`, {anchorTerm USize}`USize` 같은 고정 폭 정수 타입에 인스턴스가 있다.
마지막 타입의 폭은 현재 플랫폼의 워드 크기로, 보통 32비트나 64비트다.
오버로딩된 비트 연산자는 다음과 같다.

:::table +header
*
 -  식
 -  풀어 쓴 식
 -  클래스 이름

*
 -  {anchorTerm bAndDesugar}`x &&& y`
 -  {anchorTerm bAndDesugar}`HAnd.hAnd x y`
 -  {moduleName}`HAnd`
*
 -  {anchorTerm bOrDesugar}`x ||| y`
 -  {anchorTerm bOrDesugar}`HOr.hOr x y`
 -  {moduleName}`HOr`
*
 -  {anchorTerm bXorDesugar}`x ^^^ y`
 -  {anchorTerm bXorDesugar}`HXor.hXor x y`
 -  {moduleName}`HXor`
*
 -  {anchorTerm complementDesugar}`~~~x`
 -  {anchorTerm complementDesugar}`Complement.complement x`
 -  {moduleName}`Complement`
*
 -  {anchorTerm shrDesugar}`x >>> y`
 -  {anchorTerm shrDesugar}`HShiftRight.hShiftRight x y`
 -  {moduleName}`HShiftRight`
*
 -  {anchorTerm shlDesugar}`x <<< y`
 -  {anchorTerm shlDesugar}`HShiftLeft.hShiftLeft x y`
 -  {moduleName}`HShiftLeft`

:::

{anchorName chapterIntro}`And`와 {anchorName chapterIntro}`Or`는 이미 논리 연산자의 이름으로 쓰인다. 그래서 {anchorName chapterIntro}`HAnd`와 {anchorName chapterIntro}`HOr`의 동종 연산 클래스는 {anchorName chapterIntro}`And`와 {anchorName chapterIntro}`Or` 대신 각각 {anchorName moreOps}`AndOp`와 {anchorName moreOps}`OrOp`라고 한다.

# 동등성과 순서
%%%
tag := "equality-and-ordering"
%%%

두 값이 같은지 검사할 때는 보통 ‘불리언 동등성’(Boolean equality)을 줄인 이름인 {moduleName}`BEq` 클래스를 쓴다.
Lean은 정리 증명기로도 쓰이므로 동등성을 나타내는 연산자가 두 종류다.
 * {termAnchor "--tech-term-Boolean-equality"}[]{deftech (key := "Boolean equality")}[*불리언 동등성*]은 다른 프로그래밍 언어에서도 볼 수 있는 동등성 검사다. 두 값을 받아 {anchorName CoeBoolProp}`Bool` 값을 반환하는 함수이며, Python이나 C#에서처럼 등호 두 개로 쓴다. Lean은 순수 함수형 언어라서 포인터를 직접 관찰할 수 없으므로 참조가 같은지와 값이 같은지를 별개로 구별하지 않는다.
 * {termAnchor "--tech-term-Propositional-equality"}[]{deftech (key := "propositional equality")}[*명제적 등식*](propositional equality)은 두 대상이 같다는 수학적 진술이다. 함수를 호출하는 것이 아니라 증명할 수 있는 명제를 만드는 것으로, 등호 하나로 쓴다. 명제적 등식은 두 대상이 같다는 증거를 분류하는 타입과 같다.

두 개념 모두 중요하지만 쓰임새가 다르다.
프로그램에서 두 값이 같은지에 따라 결정을 내려야 할 때는 불리언 동등성을 쓴다.
예를 들어 {anchorTerm boolEqTrue}`"Octopus" ==  "Cuttlefish"`의 값은 {anchorTerm boolEqTrue}`false`이고 {anchorTerm boolEqFalse}`"Octopodes" ==  "Octo".append "podes"`의 값은 {anchorTerm boolEqFalse}`true`다.
하지만 함수처럼 동등성을 검사할 수 없는 값도 있다. 예를 들어 {anchorTerm functionEq}`(fun (x : Nat) => 1 + x) == (Nat.succ ·)`를 입력하면 다음 오류가 난다.
```anchorError functionEq
failed to synthesize instance of type class
  BEq (Nat → Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
메시지에서 알 수 있듯이 {lit}`==`는 타입 클래스로 오버로딩된다.
식 {anchorTerm beqDesugar}`x == y`은 {anchorTerm beqDesugar}`BEq.beq x y`의 축약 표기다.

명제적 등식은 프로그램을 실행하라는 명령이 아니라 수학적 진술이다.
명제는 어떤 진술의 증거를 나타내는 타입과 같으므로 명제적 등식은 불리언 동등성보다는 {anchorName readFile}`String`이나 {anchorTerm moreOps}`Nat → List Int` 같은 타입에 더 가깝다.
따라서 자동으로 참인지 검사할 수 있다는 보장은 없다.
하지만 타입만 같으면 어떤 두 식이 같다는 진술이든 Lean에서 쓸 수 있다.
{anchorTerm functionEqProp}`(fun (x : Nat) => 1 + x) = (Nat.succ ·)`도 의미 있는 진술이다. 수학에서 두 함수는 같은 입력을 같은 출력에 대응시키면 같으므로 이 진술은 실제로 참이다. Lean이 이 사실을 인정하게 하려면 한 줄짜리 증명이 필요하다.

대체로 Lean으로 프로그래밍할 때는 명제보다 불리언 함수를 쓰는 편이 쉽다.
다만 {moduleName}`Bool`의 생성자 이름이 {moduleName}`true`와 {moduleName}`false`라는 점에서 짐작할 수 있듯이 이 구별이 늘 뚜렷하지는 않다.
일부 명제는 _결정 가능_해서 불리언 함수처럼 검사할 수 있다.
명제의 참·거짓을 판정하는 함수를 _결정 절차_라고 한다. 이 함수는 명제가 참이거나 거짓이라는 _증거_를 반환한다.
자연수의 등식과 부등식, 문자열의 등식은 결정 가능하다. 결정 가능한 명제들을 ‘그리고’나 ‘또는’으로 결합한 명제도 결정 가능하다.

:::paragraph
Lean의 {kw}`if`는 결정 가능한 명제를 조건으로 받을 수 있다.
예를 들어 {anchorTerm twoLessFour}`2 < 4`는 명제다.
```anchor twoLessFour
#check 2 < 4
```
```anchorInfo twoLessFour
2 < 4 : Prop
```
그래도 {kw}`if`의 조건으로 쓰는 데 아무 문제가 없다.
예를 들어 {anchorTerm ifProp}`if 2 < 4 then 1 else 2`의 타입은 {moduleName}`Nat`이고 평가 결과는 {anchorTerm ifProp}`1`이다.
:::

모든 명제가 결정 가능한 것은 아니다.
모두 결정 가능하다면 컴퓨터가 결정 절차를 실행하기만 해도 참인 명제를 모두 증명할 수 있으니 수학자들은 일자리를 잃을 것이다.
구체적으로 말하면 결정 가능한 명제에는 결정 절차를 담은 {anchorName DecLTLEPos}`Decidable` 타입 클래스의 인스턴스가 있다.
결정 가능하지 않은 명제를 {anchorName CoeBoolProp}`Bool` 값처럼 쓰려 하면 {anchorName DecLTLEPos}`Decidable` 인스턴스를 찾지 못한다. 예를 들어 {anchorTerm funEqDec}`if (fun (x : Nat) => 1 + x) = (Nat.succ ·) then "yes" else "no"`을 입력하면 다음 메시지가 나온다.
```anchorError funEqDec
failed to synthesize instance of type class
  Decidable ((fun x => 1 + x) = fun x => x.succ)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

다음 표의 명제는 보통 결정 가능하며, 각 표기는 타입 클래스로 오버로딩한다.

:::table +header
*
 -  식
 -  풀어 쓴 식
 -  클래스 이름
*
 -  {anchorTerm ltDesugar}`x < y`
 -  {anchorTerm ltDesugar}`LT.lt x y`
 -  {moduleName}`LT`
*
 -  {anchorTerm leDesugar}`x ≤ y`
 -  {anchorTerm leDesugar}`LE.le x y`
 -  {moduleName}`LE`
*
 -  {anchorTerm gtDesugar}`x > y`
 -  {anchorTerm gtDesugar}`LT.lt y x`
 -  {moduleName}`LT`
*
 -  {anchorTerm geDesugar}`x ≥ y`
 -  {anchorTerm geDesugar}`LE.le y x`
 -  {moduleName}`LE`
:::

아직 새 명제를 정의하는 방법을 배우지 않았으므로 {moduleName}`LT`와 {moduleName}`LE`의 인스턴스를 처음부터 정의하기는 어려울 수 있다.
하지만 기존 인스턴스로 새 인스턴스를 정의할 수 있다.
예를 들어 {anchorName LTPos}`Pos`의 {moduleName}`LT` 및 {moduleName}`LE` 인스턴스는 {moduleName}`Nat`에 이미 있는 인스턴스를 쓰면 된다.

```anchor LTPos
instance : LT Pos where
  lt x y := LT.lt x.toNat y.toNat
```

```anchor LEPos
instance : LE Pos where
  le x y := LE.le x.toNat y.toNat
```
Lean은 인스턴스를 합성할 때 명제의 정의를 펼치지 않으므로 이 명제들이 기본적으로 결정 가능한 것은 아니다.
이 간극은 인스턴스가 있으면 찾아 주는 {anchorName DecLTLEPos}`inferInstance` 연산자로 메울 수 있다.
다음 타입 명시는 {anchorName DecLTLEPos}`inferInstance`가 정의를 펼친 형태인 {anchorTerm DecLTLEPos}`Decidable (x.toNat < y.toNat)`와 {anchorTerm DecLTLEPos}`Decidable (x.toNat ≤ y.toNat)`의 인스턴스를 추론하도록 한다.

```anchor DecLTLEPos
instance {x : Pos} {y : Pos} : Decidable (x < y) :=
  (inferInstance : Decidable (x.toNat < y.toNat))

instance {x : Pos} {y : Pos} : Decidable (x ≤ y) :=
  (inferInstance : Decidable (x.toNat ≤ y.toNat))
```
타입 검사기는 두 명제의 정의가 일치하는지 확인한다. 둘을 혼동하면 오류가 난다.
```anchor LTLEMismatch
instance {x : Pos} {y : Pos} : Decidable (x ≤ y) :=
  (inferInstance : Decidable (x.toNat < y.toNat))
```
```anchorError LTLEMismatch
Type mismatch
  inferInstance
has type
  Decidable (x.toNat < y.toNat)
but is expected to have type
  Decidable (x ≤ y)
```

:::paragraph
{lit}`<`, {lit}`==`, {lit}`>`로 값을 따로 비교하면 비효율적일 수 있다.
한 값이 다른 값보다 작은지 확인한 뒤 같은지도 확인하려면 큰 자료구조를 두 번 순회해야 할 수 있다.
Java와 C#에서는 세 연산을 한꺼번에 수행하도록 클래스에서 재정의할 수 있는 표준 메서드를 제공한다. 이름은 각각 {java}`compareTo`와 {CSharp}`CompareTo`다.
메서드를 호출한 객체가 인수보다 작으면 음의 정수, 같으면 0, 크면 양의 정수를 반환한다.
Lean은 정수에 여러 의미를 부여하는 대신 세 경우를 나타내는 내장 귀납적 타입을 제공한다.
```anchor Ordering
inductive Ordering where
  | lt
  | eq
  | gt
```
{anchorName OrdPos}`Ord` 타입 클래스의 메서드를 오버로딩해 이 비교 결과를 구할 수 있다.
{anchorName OrdPos}`Pos`에 대해서는 다음처럼 구현할 수 있다.
```anchor OrdPos
def Pos.comp : Pos → Pos → Ordering
  | Pos.one, Pos.one => Ordering.eq
  | Pos.one, Pos.succ _ => Ordering.lt
  | Pos.succ _, Pos.one => Ordering.gt
  | Pos.succ n, Pos.succ k => comp n k

instance : Ord Pos where
  compare := Pos.comp
```
Java에서 {java}`compareTo`를 쓸 만한 상황이라면 Lean에서는 {moduleName}`Ord.compare`를 쓰면 된다.
:::

# 해싱
%%%
tag := "hashing"
%%%

Java와 C#의 {java}`hashCode`와 {CSharp}`GetHashCode` 메서드는 각각 해시 테이블 같은 자료구조에서 사용할 값의 해시를 계산한다.
Lean에서 이에 대응하는 타입 클래스는 {anchorName Hashable}`Hashable`이다.

```anchor Hashable
class Hashable (α : Type) where
  hash : α → UInt64
```
두 값의 타입에 대한 {moduleName}`BEq` 인스턴스가 두 값을 같다고 판정하면 해시도 같아야 한다.
즉 {anchorTerm HashableSpec}`x == y`이면 {anchorTerm HashableSpec}`hash x == hash y`여야 한다.
{anchorTerm HashableSpec}`x ≠ y`라고 해서 반드시 {anchorTerm HashableSpec}`hash x`와 {anchorTerm HashableSpec}`hash y`가 다른 것은 아니다. {moduleName}`UInt64` 값의 개수는 유한하지만 {moduleName}`Nat` 값은 무한히 많기 때문이다. 다만 서로 다른 값의 해시도 서로 다를 가능성이 높아야 해싱을 이용하는 자료구조의 성능이 좋아진다.
Java와 C#에서도 같은 성질을 기대한다.

표준 라이브러리의 {anchorTerm mixHash}`mixHash` 함수는 타입이 {anchorTerm mixHash}`UInt64 → UInt64 → UInt64`이며, 한 생성자에 속한 여러 필드의 해시를 결합할 때 쓸 수 있다.
귀납적 데이터 타입에서는 각 생성자에 서로 다른 수를 배정한 다음 그 수와 각 필드의 해시를 섞으면 쓸 만한 해시 함수를 만들 수 있다.
예를 들어 {anchorName HashablePos}`Pos`에 대한 {anchorName HashablePos}`Hashable` 인스턴스는 다음과 같이 작성한다.

```anchor HashablePos
def hashPos : Pos → UInt64
  | Pos.one => 0
  | Pos.succ n => mixHash 1 (hashPos n)

instance : Hashable Pos where
  hash := hashPos
```

:::paragraph
다형적 타입의 {anchorTerm HashableNonEmptyList}`Hashable` 인스턴스에서도 재귀적인 인스턴스 탐색을 활용할 수 있다.
{anchorTerm HashableNonEmptyList}`NonEmptyList α` 값의 해시를 구하려면 {anchorName HashableNonEmptyList}`α` 값의 해시를 구할 수 있어야 한다.
```anchor HashableNonEmptyList
instance [Hashable α] : Hashable (NonEmptyList α) where
  hash xs := mixHash (hash xs.head) (hash xs.tail)
```
:::
:::paragraph
이진 트리의 {anchorName TreeHash}`BEq`와 {anchorName TreeHash}`Hashable` 구현에는 재귀와 재귀적인 인스턴스 탐색이 모두 쓰인다.

```anchor TreeHash
inductive BinTree (α : Type) where
  | leaf : BinTree α
  | branch : BinTree α → α → BinTree α → BinTree α

def eqBinTree [BEq α] : BinTree α → BinTree α → Bool
  | BinTree.leaf, BinTree.leaf =>
    true
  | BinTree.branch l x r, BinTree.branch l2 x2 r2 =>
    x == x2 && eqBinTree l l2 && eqBinTree r r2
  | _, _ =>
    false

instance [BEq α] : BEq (BinTree α) where
  beq := eqBinTree

def hashBinTree [Hashable α] : BinTree α → UInt64
  | BinTree.leaf =>
    0
  | BinTree.branch left x right =>
    mixHash 1
      (mixHash (hashBinTree left)
        (mixHash (hash x)
          (hashBinTree right)))

instance [Hashable α] : Hashable (BinTree α) where
  hash := hashBinTree
```
:::

# 표준 클래스의 인스턴스 자동 생성
%%%
tag := "deriving-standard-classes"
%%%

{moduleName}`BEq`나 {moduleName}`Hashable` 같은 클래스의 인스턴스를 직접 구현하는 일은 꽤 번거롭다.
Lean은 여러 타입 클래스에서 기대한 대로 동작하는 인스턴스를 컴파일러가 자동으로 만들어 주는 *인스턴스 자동 생성*(deriving) 기능을 제공한다.
사실 {ref "polymorphism"}[다형성을 처음 소개한 절]에 나오는 {anchorName Firewood (module:=Examples.Intro)}`Firewood` 정의의 {anchorTerm Firewood (module := Examples.Intro)}`deriving Repr`도 인스턴스 자동 생성의 한 예다.

인스턴스를 자동 생성하는 방식은 두 가지다.
첫 번째는 구조체나 귀납적 타입을 정의할 때 쓰는 방법이다. 타입 선언 끝에 {kw}`deriving`을 붙이고 인스턴스를 자동 생성할 클래스들의 이름을 나열한다.
이미 정의한 타입에는 독립된 {kw}`deriving` 명령을 쓸 수 있다.
{kw}`deriving instance`{lit}` C1, C2, ... `{kw}`for`{lit}` T`라고 쓰면 이미 정의한 타입 {lit}`T`에 대해 {lit}`C1, C2, ...`의 인스턴스들을 자동 생성한다.

{anchorName BEqHashableDerive}`Pos`와 {anchorName BEqHashableDerive}`NonEmptyList`에는 아주 짧은 코드만으로 {moduleName}`BEq`와 {moduleName}`Hashable` 인스턴스를 자동 생성할 수 있다.

```anchor BEqHashableDerive
deriving instance BEq, Hashable for Pos
deriving instance BEq, Hashable for NonEmptyList
```

적어도 다음 클래스들에 대해서는 인스턴스를 자동 생성할 수 있다.

 * {moduleName}`Inhabited`
 * {moduleName}`BEq`
 * {moduleName}`Repr`
 * {moduleName}`Hashable`
 * {moduleName}`Ord`

다만 자동으로 얻은 {moduleName}`Ord` 인스턴스가 특정 프로그램에서 원하는 순서를 정확하게 따르지 않을 수 있다.
그럴 때는 {moduleName}`Ord` 인스턴스를 직접 작성해도 된다.
Lean을 능숙하게 쓰면 인스턴스 자동 생성를 지원하는 클래스의 종류도 확장할 수 있다.

인스턴스를 자동 생성하면 코드를 빠르게 작성하고 쉽게 읽을 수 있을 뿐 아니라, 타입의 정의가 바뀔 때 인스턴스도 함께 갱신되므로 유지 보수가 쉬워진다.
데이터 타입을 수정한 변경 내역을 검토할 때도 동등성 검사와 해시 계산을 기계적으로 수정한 줄들이 끼어들지 않아 무엇이 달라졌는지 파악하기 쉽다.

# 이어 붙이기
%%%
tag := "append-class"
%%%

많은 데이터 타입에는 두 값을 이어 붙이는 연산자가 있다.
Lean에서는 {anchorName HAppend}`HAppend` 타입 클래스로 이 연산을 오버로딩한다. 앞서 본 산술 연산자처럼 이종 연산이다.

```anchor HAppend
class HAppend (α : Type) (β : Type) (γ : outParam Type) where
  hAppend : α → β → γ
```
{anchorTerm desugarHAppend}`xs ++ ys` 표기는 {anchorTerm desugarHAppend}`HAppend.hAppend xs ys`로 풀어 쓴다.
양쪽 타입이 같다면 익숙한 방식대로 {moduleName}`Append` 인스턴스를 구현하는 것으로 충분하다.

```anchor AppendNEList
instance : Append (NonEmptyList α) where
  append xs ys :=
    { head := xs.head, tail := xs.tail ++ ys.head :: ys.tail }
```

위의 인스턴스를 정의하고 나서
```anchor appendSpiders
#eval idahoSpiders ++ idahoSpiders
```
이 식을 평가하면 다음 결과가 나온다.
```anchorInfo appendSpiders
{ head := "Banded Garden Spider",
  tail := ["Long-legged Sac Spider",
           "Wolf Spider",
           "Hobo Spider",
           "Cat-faced Spider",
           "Banded Garden Spider",
           "Long-legged Sac Spider",
           "Wolf Spider",
           "Hobo Spider",
           "Cat-faced Spider"] }
```

마찬가지로 {moduleName}`HAppend` 인스턴스를 정의하면 일반 리스트 뒤에 비어 있지 않은 리스트를 이어 붙일 수도 있다.

역자주: 원문 설명과 아래 예제는 두 피연산자의 순서가 반대다. 실제로 정의한 인스턴스에서는 비어 있지 않은 리스트가 왼쪽에, 일반 리스트가 오른쪽에 온다.

```anchor AppendNEListList
instance : HAppend (NonEmptyList α) (List α) (NonEmptyList α) where
  hAppend xs ys :=
    { head := xs.head, tail := xs.tail ++ ys }
```
이 인스턴스가 있을 때 다음 식을 평가하면
```anchor appendSpidersList
#eval idahoSpiders ++ ["Trapdoor Spider"]
```
다음 결과가 나온다.
```anchorInfo appendSpidersList
{ head := "Banded Garden Spider",
  tail := ["Long-legged Sac Spider", "Wolf Spider", "Hobo Spider", "Cat-faced Spider", "Trapdoor Spider"] }
```

# 펑터
%%%
tag := "Functor"
%%%

다형적 타입에 그 안의 모든 원소를 주어진 함수로 변환하는 {anchorName FunctorDef}`map`의 오버로딩이 있으면 그 타입을 {termAnchor "--tech-term-functor"}[]{deftech (key := "functor")}[*펑터*](functor)라고 한다.
대다수 언어가 이 용어를 쓰지만 C#에서 {anchorName FunctorDef}`map`에 대응하는 연산의 이름은 {CSharp}`System.Linq.Enumerable.Select`다.
예를 들어 리스트에 함수를 매핑하면 각 원소에 그 함수를 적용한 결과로 이루어진 새 리스트가 생긴다.
{anchorName optionFMeta}`Option`에 함수 {anchorName optionFMeta}`f`을 매핑하면 {anchorName optionFMeta}`none`은 그대로 두고 {anchorTerm optionFMeta}`some x`를 {anchorTerm optionFMeta}`some (f x)`로 바꾼다.

펑터 몇 가지에서 {anchorName FunctorDef}`Functor` 인스턴스가 {anchorName FunctorDef}`map`을 어떻게 오버로딩하는지 예를 보자.
 * {anchorTerm mapList}`Functor.map (· + 5) [1, 2, 3]`의 값은 {anchorTerm mapList}`[6, 7, 8]`이다.
 * {anchorTerm mapOption}`Functor.map toString (some (List.cons 5 List.nil))`의 값은 {anchorTerm mapOption}`some "[5]"`이다.
 * {anchorTerm mapListList}`Functor.map List.reverse [[1, 2, 3], [4, 5, 6]]`의 값은 {anchorTerm mapListList}`[[3, 2, 1], [6, 5, 4]]`이다.

자주 쓰는 연산인데 {anchorName mapList}`Functor.map`은 이름이 다소 길다. 그래서 Lean은 함수를 매핑하는 중위 연산자 {lit}`<$>`도 제공한다.
앞의 예들을 다시 쓰면 다음과 같다.
 * {anchorTerm mapInfixList}`(· + 5) <$> [1, 2, 3]`의 값은 {anchorTerm mapInfixList}`[6, 7, 8]`이다.
 * {anchorTerm mapInfixOption}`toString <$> (some (List.cons 5 List.nil))`의 값은 {anchorTerm mapInfixOption}`some "[5]"`이다.
 * {anchorTerm mapInfixListList}`List.reverse <$> [[1, 2, 3], [4, 5, 6]]`의 값은 {anchorTerm mapInfixListList}`[[3, 2, 1], [6, 5, 4]]`이다.

{anchorTerm FunctorNonEmptyList}`NonEmptyList`에 대해 {anchorTerm FunctorNonEmptyList}`Functor` 인스턴스를 정의하려면 {anchorName FunctorNonEmptyList}`map` 함수를 지정해야 한다.

```anchor FunctorNonEmptyList
instance : Functor NonEmptyList where
  map f xs := { head := f xs.head, tail := f <$> xs.tail }
```
여기서 {anchorTerm FunctorNonEmptyList}`map`은 꼬리 쪽 원소들에 함수를 매핑할 때 {moduleName}`List`의 {anchorTerm FunctorNonEmptyList}`Functor` 인스턴스를 쓴다.
인스턴스는 {anchorTerm FunctorNonEmptyListA}`NonEmptyList α`가 아닌 {anchorTerm FunctorNonEmptyList}`NonEmptyList`에 대해 정의한다. 타입 인수 {anchorTerm FunctorNonEmptyListA}`α`는 어느 인스턴스를 쓸지 결정하는 데 관여하지 않기 때문이다.
{anchorTerm FunctorNonEmptyList}`NonEmptyList`에는 _원소의 타입에 관계없이_ 함수를 매핑할 수 있다.
{anchorTerm FunctorNonEmptyListA}`α`가 클래스의 매개변수라면 {anchorTerm FunctorNonEmptyListA}`NonEmptyList Nat`에서만 동작하는 {anchorTerm FunctorNonEmptyList}`Functor` 인스턴스도 만들 수 있을 것이다. 하지만 펑터라면 원소의 타입에 관계없이 {anchorName FunctorNonEmptyList}`map`을 쓸 수 있어야 한다.

:::paragraph
{anchorTerm FunctorPPoint}`PPoint`에 대한 {anchorTerm FunctorPPoint}`Functor` 인스턴스는 다음과 같다.

```anchor FunctorPPoint
instance : Functor PPoint where
  map f p := { x := f p.x, y := f p.y }
```
여기서는 {anchorName FunctorPPoint}`f`를 {anchorName FunctorPPoint}`x`와 {anchorName FunctorPPoint}`y`에 각각 적용했다.
:::

펑터 안에 또 다른 펑터가 들어 있어도 함수를 매핑할 때는 한 겹만 내려간다.
예를 들어 {anchorTerm NEPP}`NonEmptyList (PPoint Nat)`에 {anchorName FunctorPPoint}`map`을 쓸 때 매핑할 함수의 인수 타입은 {moduleName}`Nat`가 아니라 {anchorTerm NEPP}`PPoint Nat`여야 한다.

{anchorName FunctorLaws}`Functor` 클래스의 정의에는 아직 소개하지 않은 기능이 하나 더 쓰인다. 바로 메서드의 기본 정의다.
보통 클래스에는 의미상 함께 쓰이는 최소한의 오버로딩 가능 연산만 지정한다. 그런 다음 인스턴스 암시적 인수를 받는 다형적 함수를 정의해 그 연산으로 더 풍부한 라이브러리를 구축한다.
예를 들어 {anchorName concat}`concat`은 이어 붙일 수 있는 값을 원소로 갖는 비어 있지 않은 리스트라면 어느 것이든 받아 원소들을 하나로 이어 붙인다.

```anchor concat
def concat [Append α] (xs : NonEmptyList α) : α :=
  let rec catList (start : α) : List α → α
    | [] => start
    | (z :: zs) => catList (start ++ z) zs
  catList xs.head xs.tail
```
하지만 일부 클래스에는 데이터 타입의 내부 구조를 알면 더 효율적으로 구현할 수 있는 연산이 있다.

이럴 때는 메서드에 기본 정의를 줄 수 있다. 다른 메서드로 구현한 코드를 기본값으로 제공하는 것이다.
인스턴스를 작성하는 쪽에서는 필요하면 더 효율적인 구현으로 바꿀 수 있다.
{kw}`class` 정의에서 메서드에 {lit}`:=`를 써서 기본 정의를 지정한다.

{anchorName FunctorDef}`Functor`의 경우, 매핑할 함수가 인수를 쓰지 않을 때 {anchorName FunctorDef}`map`을 더 효율적으로 구현할 수 있는 타입이 있다.
인수를 무시하는 함수는 언제나 같은 값을 반환하므로 *상수 함수*(constant function)라고 한다.
다음은 {anchorName FunctorDef}`mapConst`의 기본 구현을 포함한 {anchorName FunctorDef}`Functor`의 정의다.

```anchor FunctorDef
class Functor (f : Type → Type) where
  map : {α β : Type} → (α → β) → f α → f β

  mapConst {α β : Type} (x : α) (coll : f β) : f α :=
    map (fun _ => x) coll
```

{moduleName}`BEq`와 일관되지 않는 {anchorName HashableSpec}`Hashable` 인스턴스에 버그가 있듯이, 함수를 매핑하면서 데이터의 자리를 바꾸는 {moduleName}`Functor` 인스턴스에도 버그가 있다.
예를 들어 {moduleName}`List`의 잘못된 {moduleName}`Functor` 인스턴스는 인수를 버리고 늘 빈 리스트를 반환하거나 리스트를 뒤집을 수 있다.
{moduleName}`PPoint`의 잘못된 {moduleName}`Functor` 인스턴스라면 {anchorName FunctorPPointBad}`x`와 {anchorName FunctorPPointBad}`y` 필드 양쪽에 {anchorTerm FunctorPPointBad}`f x`를 넣거나 두 필드를 맞바꿀 수도 있다.
구체적으로 {anchorName FunctorDef}`Functor` 인스턴스는 두 규칙을 지켜야 한다.
 1. 항등 함수를 매핑하면 원래 인수를 얻어야 한다.
 2. 두 함수를 합성한 뒤 매핑한 결과는 각 함수를 매핑하는 연산을 합성한 결과와 같아야 한다.

첫째 규칙을 식으로 쓰면 {anchorTerm FunctorLaws}`id <$> x`이 {anchorTerm FunctorLaws}`x`와 같다는 뜻이다.
둘째 규칙은 {anchorTerm FunctorLaws}`map (fun y => f (g y)) x`가 {anchorTerm FunctorLaws}`map f (map g x)`와 같다는 뜻이다.
함수 합성 {anchorTerm compDef}`f ∘ g`는 {anchorTerm compDef}`fun y => f (g y)`라고 써도 된다.
이 규칙에 따르면 {anchorName FunctorDef}`map`을 구현하면서 원소의 위치를 바꾸거나 일부 원소를 버릴 수 없다.

# 마주칠 수 있는 메시지
%%%
tag := "standard-classes-messages"
%%%

모든 클래스의 인스턴스를 Lean이 유도해 줄 수 있는 것은 아니다.
예를 들어 다음 코드를 입력하면
```anchor derivingNotFound
deriving instance ToString for NonEmptyList
```
이런 오류가 난다.
```anchorError derivingNotFound
No deriving handlers have been implemented for class `ToString`
```
{anchorTerm derivingNotFound}`deriving instance` 명령을 실행하면 Lean은 타입 클래스의 인스턴스를 만드는 코드 생성기를 내부 표에서 찾는다.
생성기가 있으면 주어진 타입에 대해 실행해 인스턴스를 만든다.
위 메시지는 {anchorName derivingNotFound}`ToString`의 코드 생성기를 찾지 못했다는 뜻이다.

# 연습문제
%%%
tag := "standard-classes-exercises"
%%%

 * {anchorTerm moreOps}`HAppend (List α) (NonEmptyList α) (NonEmptyList α)` 인스턴스를 작성하고 테스트하라.
 * 이진 트리 데이터 타입에 대해 {anchorTerm FunctorLaws}`Functor` 인스턴스를 구현하라.
