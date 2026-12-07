module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes.DB"

#doc (Manual) "예제: 타입이 있는 질의" =>
%%%
file := "Worked-Example___-Typed-Queries"
tag := "typed-queries"
%%%

인덱스를 갖는 타입족은 다른 언어와 비슷한 방식으로 쓸 수 있는 API를 만들 때 특히 유용하다. 예를 들어 잘못된 HTML을 만들 수 없도록 HTML 생성자 라이브러리를 작성하거나, 설정 파일 형식의 세부 규칙을 표현하거나, 복잡한 업무 제약을 모델링할 수 있다. 이 절에서는 인덱스를 갖는 타입족으로 관계 대수의 일부를 Lean에 구현한다. 더 강력한 데이터베이스 질의 언어를 만드는 데 쓸 기법을 간단한 예로 살펴보자.

여기서 구현할 관계 대수는 필드 이름이 겹치지 않아야 한다는 등의 조건을 타입 시스템으로 강제한다. 또 타입 수준 계산으로 질의가 반환하는 값의 타입에 스키마를 반영한다. 다만 실제 데이터베이스 시스템과는 차이가 있다. 데이터베이스를 연결 리스트의 연결 리스트로 나타내고, 타입 시스템은 SQL보다 훨씬 단순하며, 관계 대수의 연산자들도 SQL의 연산자와 딱 들어맞지는 않는다. 그래도 유용한 원리와 기법을 살펴보기에는 충분한 규모다.

# 데이터의 유니버스
%%%
tag := "typed-query-data-universe"
%%%

이 관계 대수에서 열에 담을 수 있는 기본 데이터의 타입은 {anchorName DBType}`Int`, {anchorName DBType}`String`, {anchorName DBType}`Bool`이다. 이 타입들을 유니버스 {anchorName DBType}`DBType`로 나타낸다.

```anchor DBType
inductive DBType where
  | int | string | bool

abbrev DBType.asType : DBType → Type
  | .int => Int
  | .string => String
  | .bool => Bool
```

{anchorName DBType}`DBType.asType`을 쓰면 이 코드들을 타입으로 해석할 수 있다. 다음 예를 보자.
```anchor mountHoodEval
#eval ("Mount Hood" : DBType.string.asType)
```
```anchorInfo mountHoodEval
"Mount Hood"
```

데이터베이스의 세 타입 중 어느 타입의 값이든 같은지 비교할 수 있다. 다만 Lean이 이를 알게 하려면 조금 더 작업해야 한다. 바로 {anchorName BEqDBType}`BEq`를 쓰려고 하면 실패한다.
```anchor dbEqNoSplit
def DBType.beq (t : DBType) (x y : t.asType) : Bool :=
  x == y
```
```anchorError dbEqNoSplit
failed to synthesize instance of type class
  BEq t.asType

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
앞에서 본 중첩 쌍의 유니버스에서처럼 타입 클래스 탐색은 {anchorName dbEqNoSplit}`t`의 가능한 값을 하나씩 검사해 주지 않는다. 패턴 매칭으로 {anchorTerm dbEq}`x`와 {anchorName dbEq}`y`의 타입을 구체화하면 해결할 수 있다.

```anchor dbEq
def DBType.beq (t : DBType) (x y : t.asType) : Bool :=
  match t with
  | .int => x == y
  | .string => x == y
  | .bool => x == y
```
이 버전의 함수에서 {anchorName dbEq}`x`와 {anchorName dbEq}`y`의 타입은 세 경우에 각각 {anchorName DBType}`Int`, {anchorName DBType}`String`, {anchorName DBType}`Bool`이다. 이 세 타입에는 모두 {anchorName BEqDBType}`BEq` 인스턴스가 있다. {anchorName dbEq}`DBType.beq`의 정의를 이용하면 {anchorName DBType}`DBType`의 코드가 가리키는 타입에 {anchorName BEqDBType}`BEq` 인스턴스를 정의할 수 있다.

```anchor BEqDBType
instance {t : DBType} : BEq t.asType where
  beq := t.beq
```
이는 코드 자체를 위한 다음 인스턴스와 다르다.

```anchor BEqDBTypeCodes
instance : BEq DBType where
  beq
    | .int, .int => true
    | .string, .string => true
    | .bool, .bool => true
    | _, _ => false
```
앞의 인스턴스는 코드가 나타내는 타입의 값끼리 비교하고, 뒤의 인스턴스는 코드끼리 비교한다.

같은 기법으로 {anchorName ReprAsType}`Repr` 인스턴스도 작성할 수 있다. {anchorName ReprAsType}`Repr` 클래스의 메서드 이름이 {anchorName ReprAsType}`reprPrec`인 이유는 값을 표시할 때 연산자의 우선순위 같은 요소를 고려하도록 설계했기 때문이다. 의존적 패턴 매칭으로 타입을 구체화하면 {anchorName DBType}`Int`, {anchorName DBType}`String`, {anchorName DBType}`Bool`의 {anchorName ReprAsType}`Repr` 인스턴스가 제공하는 {anchorName ReprAsType}`reprPrec` 메서드를 쓸 수 있다.

```anchor ReprAsType
instance {t : DBType} : Repr t.asType where
  reprPrec :=
    match t with
    | .int => reprPrec
    | .string => reprPrec
    | .bool => reprPrec
```

# 스키마와 테이블
%%%
tag := "schemas"
%%%

스키마는 데이터베이스의 각 열에 이름과 타입을 지정한다.

```anchor Schema
structure Column where
  name : String
  contains : DBType

abbrev Schema := List Column
```
스키마는 테이블의 행을 기술하는 유니버스로 볼 수 있다. 빈 스키마에서 행의 타입은 유닛 타입이다. 열이 하나뿐이면 그 열의 값 자체가 행이고, 열이 둘 이상이면 튜플로 행을 나타낸다.

```anchor Row
abbrev Row : Schema → Type
  | [] => Unit
  | [col] => col.contains.asType
  | col1 :: col2 :: cols => col1.contains.asType × Row (col2::cols)
```

{ref "prod"}[곱 타입을 처음 소개한 절]에서 보았듯이 Lean의 곱 타입과 튜플은 오른쪽으로 결합한다. 따라서 오른쪽으로 중첩된 쌍은 보통의 평평한 튜플과 동등하다.

테이블은 같은 스키마를 따르는 행들의 리스트다.

```anchor Table
abbrev Table (s : Schema) := List (Row s)
```
예를 들어 산봉우리를 방문한 기록은 {anchorName peak}`peak` 스키마로 나타낼 수 있다.

```anchor peak
abbrev peak : Schema := [
  ⟨"name", .string⟩,
  ⟨"location", .string⟩,
  ⟨"elevation", .int⟩,
  ⟨"lastVisited", .int⟩
]
```
이 책의 저자가 방문한 봉우리 중 몇 곳을 추려 보면 보통의 튜플 리스트가 된다.

```anchor mountainDiary
def mountainDiary : Table peak := [
  ("Mount Nebo",       "USA",     3637, 2013),
  ("Moscow Mountain",  "USA",     1519, 2015),
  ("Himmelbjerget",    "Denmark",  147, 2004),
  ("Mount St. Helens", "USA",     2549, 2010)
]
```
다른 예로 폭포와 그 방문 기록을 살펴보자.

```anchor waterfall
abbrev waterfall : Schema := [
  ⟨"name", .string⟩,
  ⟨"location", .string⟩,
  ⟨"lastVisited", .int⟩
]
```

```anchor waterfallDiary
def waterfallDiary : Table waterfall := [
  ("Multnomah Falls", "USA", 2018),
  ("Shoshone Falls",  "USA", 2014)
]
```

## 재귀와 유니버스 다시 보기
%%%
tag := "recursion-universes-revisited"
%%%

행을 튜플로 나타내면 편리하지만 그만큼 감수할 점도 있다. {anchorName Row}`Row`가 두 기저 경우를 따로 처리하므로, 타입에 {anchorName Row}`Row`를 쓰면서 코드(여기서는 스키마)에 대한 재귀로 정의하는 함수도 그 두 경우를 구분해야 한다. 스키마에 대한 재귀로 두 행이 같은지 검사하는 함수를 정의해 보면 그 차이가 드러난다. 다음 코드는 Lean의 타입 검사를 통과하지 못한다.
```anchor RowBEqRecursion
def Row.bEq (r1 r2 : Row s) : Bool :=
  match s with
  | [] => true
  | col::cols =>
    match r1, r2 with
    | (v1, r1'), (v2, r2') =>
      v1 == v2 && bEq r1' r2'
```
```anchorError RowBEqRecursion
Type mismatch
  (v1, r1')
has type
  ?m.10 × ?m.11
but is expected to have type
  Row (col :: cols)
```
문제는 {anchorTerm RowBEqRecursion}`col :: cols` 패턴만으로 행의 타입이 충분히 구체화되지 않는다는 데 있다. Lean은 {anchorName Row}`Row` 정의의 패턴 중 열 하나짜리 {anchorTerm Row}`[col]`이 일치했는지 {anchorTerm Row}`col1 :: col2 :: cols`가 일치했는지 아직 알 수 없다. 따라서 {anchorName Row}`Row`를 계산해도 쌍의 타입까지 축약되지 않는다. 해결하려면 {anchorName RowBEq}`Row.bEq`의 정의를 {anchorName Row}`Row`와 같은 구조로 작성한다.

```anchor RowBEq
def Row.bEq (r1 r2 : Row s) : Bool :=
  match s with
  | [] => true
  | [_] => r1 == r2
  | _::_::_ =>
    match r1, r2 with
    | (v1, r1'), (v2, r2') =>
      v1 == v2 && bEq r1' r2'

instance : BEq (Row s) where
  beq := Row.bEq
```

다른 문맥에서와 달리, 타입 안에 등장하는 함수는 어떤 입력에 어떤 출력을 내는지만 봐서는 충분하지 않다. 이 타입을 쓰는 프로그램의 구조가 타입에서 일어나는 패턴 매칭과 재귀에 맞으려면 프로그램도 타입 수준 함수의 알고리즘을 따라야 한다. 원하는 방식으로 계산되는 타입 수준 함수를 고르는 일은 의존 타입 프로그래밍에서 중요한 기량이다.

## 열 포인터
%%%
tag := "column-pointers"
%%%

어떤 질의는 스키마에 특정 열이 있을 때만 의미가 있다. 예를 들어 해발 고도 1000미터를 넘는 산을 반환하는 질의는 스키마에 정수값을 담는 {anchorTerm peak}`"elevation"` 열이 있어야 의미가 있다. 스키마에 열이 있음을 나타내는 방법 하나는 바로 그 열을 가리키는 포인터를 주는 것이다. 이 포인터를 인덱스를 갖는 타입족으로 정의하면 유효하지 않은 포인터를 배제할 수 있다.

스키마에 열이 있는 경우는 둘로 나뉜다. 맨 앞에 있거나 그보다 뒤에 있다. 뒤에 있는 열도 스키마의 앞부분을 차례로 떼어 내다 보면 언젠가는 남은 꼬리의 첫 열이 된다.

인덱스를 갖는 타입족 {anchorName HasCol}`HasCol`은 이 명세를 Lean 코드로 옮긴 것이다.

```anchor HasCol
inductive HasCol : Schema → String → DBType → Type where
  | here : HasCol (⟨name, t⟩ :: _) name t
  | there : HasCol s name t → HasCol (_ :: s) name t
```
이 타입족의 세 인수는 스키마, 열 이름, 열 타입이다. 지금은 셋 다 인덱스지만, 인수 순서를 바꾸어 열 이름과 타입 다음에 스키마를 두면 이름과 타입을 매개변수로 삼을 수 있다. 스키마가 열 {anchorTerm HasCol}`⟨name, t⟩`로 시작하면 생성자 {anchorName HasCol}`here`를 쓸 수 있다. 즉 첫 열을 가리키는 이 포인터는 그 열의 이름과 타입이 원하는 것과 같을 때만 쓸 수 있다. 생성자 {anchorName HasCol}`there`는 작은 스키마 안을 가리키는 포인터를 받아 앞에 열을 하나 더 붙인 스키마 안을 가리키는 포인터로 바꾼다.

{anchorTerm peak}`"elevation"`은 {anchorName peak}`peak`의 세 번째 열이다. {anchorName HasCol}`there`로 앞의 두 열을 지나가면 남은 스키마에서는 첫 번째 열이 된다. 따라서 타입 {anchorTerm peakElevationInt}`HasCol peak "elevation" .int`에 맞는 식은 {anchorTerm peakElevationInt}`.there (.there .here)`이다. {anchorName HasCol}`HasCol`은 {anchorName Naturals}`Nat`에 타입 정보를 덧붙인 것으로도 볼 수 있다. {anchorName Naturals}`zero`는 {anchorName HasCol}`here`에, {anchorName Naturals}`succ`는 {anchorName HasCol}`there`에 대응한다. 추가된 타입 정보 덕분에 열의 위치를 하나 어긋나게 지정하는 실수를 할 수 없다.

스키마의 특정 열을 가리키는 포인터가 있으면 행에서 그 열의 값을 꺼낼 수 있다.

```anchor Rowget
def Row.get (row : Row s) (col : HasCol s n t) : t.asType :=
  match s, col, row with
  | [_], .here, v => v
  | _::_::_, .here, (v, _) => v
  | _::_::_, .there next, (_, r) => get r next
```
먼저 스키마에 패턴 매칭한다. 행이 튜플인지 단일 값인지는 스키마로 결정되기 때문이다. {anchorName HasCol}`HasCol` 값이 주어져 있고 {anchorName HasCol}`HasCol`의 두 생성자 모두 비어 있지 않은 스키마를 지정하므로 빈 스키마에 해당하는 분기는 필요 없다. 열이 하나뿐이면 포인터는 그 열을 가리켜야 하므로 {anchorName HasCol}`HasCol`의 {anchorName HasCol}`here` 생성자에만 매칭하면 된다. 열이 둘 이상이면 두 경우가 필요하다. {anchorName HasCol}`here`이면 행의 첫 값을 꺼내고, {anchorName HasCol}`there`이면 재귀 호출로 값을 찾는다. {anchorName HasCol}`HasCol` 타입이 행에 그 열이 있음을 보장하므로 {anchorName Rowget}`Row.get`은 {anchorName nullable}`Option`을 반환할 필요가 없다.

{anchorName HasCol}`HasCol`은 두 가지 역할을 한다.
 1. 스키마에 특정 이름과 타입의 열이 있다는 _증거_다.

 2. 행에서 해당 열의 값을 찾는 데 쓸 수 있는 _데이터_다.

첫 번째 역할인 증거는 명제의 쓰임새와 비슷하다. 인덱스를 갖는 타입족 {anchorName HasCol}`HasCol`의 정의는 어떤 것이 주어진 열의 존재를 뒷받침하는 증거인지를 정한 명세로 읽을 수 있다. 다만 명제와 달리 {anchorName HasCol}`HasCol`의 어떤 생성자를 썼는지가 중요하다. 두 번째 역할에서는 컬렉션 안의 데이터를 찾을 때 {anchorName Naturals}`Nat` 값을 쓰듯이 이 생성자들을 쓴다. 인덱스를 갖는 타입족으로 프로그래밍하려면 이 두 관점을 자연스럽게 오갈 수 있어야 한다.

## 부분 스키마
%%%
tag := "subschemas"
%%%

관계 대수의 중요한 연산 중 하나는 테이블이나 행을 더 작은 스키마에 _사영_하는 것이다. 작은 스키마에 없는 열은 모두 버린다. 사영이 의미 있으려면 작은 스키마가 큰 스키마의 부분 스키마여야 한다. 즉 작은 스키마의 모든 열이 큰 스키마에 있어야 한다. {anchorName HasCol}`HasCol`을 이용해 실패할 수 없는 단일 열 조회를 작성했듯이, 부분 스키마 관계를 인덱스를 갖는 타입족으로 나타내면 실패할 수 없는 사영 함수를 작성할 수 있다.

한 스키마가 다른 스키마의 부분 스키마가 되는 방법들을 인덱스를 갖는 타입족으로 정의해 보자. 작은 스키마의 모든 열이 큰 스키마에 있으면 작은 스키마가 큰 스키마의 부분 스키마라는 것이 기본 원리다. 작은 스키마가 비어 있으면 당연히 큰 스키마의 부분 스키마다. 이를 생성자 {anchorName Subschema}`nil`로 나타낸다. 작은 스키마에 열이 하나라도 있으면 그 첫 열이 큰 스키마에 있고, 작은 스키마의 나머지도 큰 스키마의 부분 스키마여야 한다. 이를 생성자 {anchorName Subschema}`cons`로 나타낸다.

```anchor Subschema
inductive Subschema : Schema → Schema → Type where
  | nil : Subschema [] bigger
  | cons :
      HasCol bigger n t →
      Subschema smaller bigger →
      Subschema (⟨n, t⟩ :: smaller) bigger
```
다시 말해 {anchorName Subschema}`Subschema`는 작은 스키마의 열마다 큰 스키마에서 그 열의 위치를 가리키는 {anchorName HasCol}`HasCol` 포인터를 하나씩 대응시킨다.

{anchorName travelDiary}`travelDiary` 스키마는 {anchorName peak}`peak`와 {anchorName waterfall}`waterfall`에 공통으로 있는 필드들로 이루어진다.

```anchor travelDiary
abbrev travelDiary : Schema :=
  [⟨"name", .string⟩, ⟨"location", .string⟩, ⟨"lastVisited", .int⟩]
```
다음 예에서 보듯이 이 스키마는 {anchorName peak}`peak`의 부분 스키마다.

```anchor peakDiarySub
example : Subschema travelDiary peak :=
  .cons .here
    (.cons (.there .here)
      (.cons (.there (.there (.there .here))) .nil))
```
하지만 이런 코드는 읽기도 어렵고 유지하기도 어렵다. 개선하는 방법 하나는 Lean이 {anchorName Subschema}`Subschema`와 {anchorName HasCol}`HasCol` 생성자를 자동으로 써 넣게 하는 것이다. {ref "props-proofs-indexing"}[명제와 증명을 다룬 막간]에서 소개한 택틱 기능을 활용하면 된다. 그 막간에서는 여러 명제의 증거를 제공하는 데 {kw}`by decide`와 {kw}`by simp`를 썼다.

여기서는 두 가지 택틱이 유용하다.
 * {kw}`constructor` 택틱은 데이터 타입의 생성자를 써서 문제를 풀도록 Lean에 지시한다.
 * {kw}`repeat` 택틱은 지정한 택틱이 실패하거나 증명이 끝날 때까지 그 택틱을 거듭 적용한다.

다음 예에서 {kw}`by constructor`라고 쓰면 {anchorName peakDiarySub}`.nil`을 직접 쓴 것과 효과가 같다.

```anchor emptySub
example : Subschema [] peak := by constructor
```
하지만 조금 더 복잡한 타입에 같은 택틱을 적용하면 실패한다.
```anchor notDone
example : Subschema [⟨"location", .string⟩] peak := by constructor
```
```anchorError notDone
unsolved goals
case a
⊢ HasCol peak "location" DBType.string

case a
⊢ Subschema [] peak
```
{lit}`unsolved goals`로 시작하는 오류는 택틱이 만들기로 한 식을 끝까지 구성하지 못했다는 뜻이다. Lean의 택틱 언어에서 _목표_란 택틱이 내부적으로 알맞은 식을 구성해 채워야 하는 타입이다. 여기서는 {kw}`constructor`가 {anchorName SubschemaNames}`Subschema.cons`를 적용했고, 남은 두 목표는 {anchorName Subschema}`cons`가 기대하는 인수 두 개에 해당한다. {kw}`constructor`를 한 번 더 쓰면 첫 번째 목표({anchorTerm SubschemaNames}`HasCol peak "location" DBType.string`)에 {anchorName SubschemaNames}`HasCol.there`를 적용한다. {anchorName peak}`peak`의 첫 번째 열은 {anchorTerm SubschemaNames}`"location"`이 아니기 때문이다.
```anchor notDone2
example : Subschema [⟨"location", .string⟩] peak := by
  constructor
  constructor
```
```anchorError notDone2
unsolved goals
case a
⊢ HasCol
  [{ name := "location", contains := DBType.string }, { name := "elevation", contains := DBType.int },
    { name := "lastVisited", contains := DBType.int }]
  "location" DBType.string

case a
⊢ Subschema [] peak
```
그런데 {kw}`constructor`를 세 번째로 쓰면 이제 {anchorName SubschemaNames}`HasCol.here`를 적용할 수 있어 첫 번째 목표가 해결된다.
```anchor notDone3
example : Subschema [⟨"location", .string⟩] peak := by
  constructor
  constructor
  constructor
```
```anchorError notDone3
unsolved goals
case a
⊢ Subschema [] peak
```
{kw}`constructor`를 네 번째로 쓰면 {anchorTerm SubschemaNames}`Subschema peak []` 목표도 해결된다.

```anchor notDone4
example : Subschema [⟨"location", .string⟩] peak := by
  constructor
  constructor
  constructor
  constructor
```
실제로 택틱 없이 써 보면 생성자가 네 번 나온다.

```anchor notDone5
example : Subschema [⟨"location", .string⟩] peak :=
  .cons (.there .here) .nil
```

{kw}`constructor`를 몇 번 써야 하는지 시행착오로 알아내는 대신 {kw}`repeat` 택틱으로 더 진행할 수 있는 동안 {kw}`constructor`를 계속 시도하도록 Lean에 지시할 수 있다.

```anchor notDone6
example : Subschema [⟨"location", .string⟩] peak := by repeat constructor
```
이렇게 하면 좀 더 흥미로운 {anchorName Subschema}`Subschema` 문제도 같은 방식으로 풀린다.

```anchor subschemata
example : Subschema travelDiary peak := by repeat constructor

example : Subschema travelDiary waterfall := by repeat constructor
```

될 때까지 무작정 생성자를 적용하는 방법은 {anchorName Naturals}`Nat`이나 {anchorTerm misc}`List Bool` 같은 타입에는 그다지 유용하지 않다. 식의 타입이 {anchorName Naturals}`Nat`이라고 해서 그 값이 _원하던_ {anchorName Naturals}`Nat` 값이란 보장은 없기 때문이다. 하지만 {anchorName HasCol}`HasCol`이나 {anchorName Subschema}`Subschema` 같은 타입에서는 인덱스가 선택의 폭을 충분히 좁혀 주어 여기서는 매번 적용할 수 있는 생성자가 하나뿐이다. 이럴 때는 프로그램 자체에 담긴 선택이 중요하지 않으므로 컴퓨터가 알맞은 생성자를 골라도 된다.

한 스키마가 다른 스키마의 부분 스키마이면 큰 스키마에 열을 하나 더 붙여도 여전히 부분 스키마다. 이 사실을 함수로 표현할 수 있다. {anchorName SubschemaAdd}`Subschema.addColumn`은 {anchorName SubschemaAdd}`smaller`가 {anchorName SubschemaAdd}`bigger`의 부분 스키마라는 증거를 받아 {anchorName SubschemaAdd}`smaller`가 {anchorTerm SubschemaAdd}`c :: bigger`의 부분 스키마라는 증거를 반환한다. 뒤의 스키마는 {anchorName SubschemaAdd}`bigger`에 열을 하나 더 붙인 것이다.

```anchor SubschemaAdd
def Subschema.addColumn :
    Subschema smaller bigger →
    Subschema smaller (c :: bigger)
  | .nil  => .nil
  | .cons col sub' => .cons (.there col) sub'.addColumn
```
부분 스키마는 작은 스키마의 각 열을 큰 스키마의 어디에서 찾을 수 있는지 알려 준다. {anchorName SubschemaAdd}`Subschema.addColumn`은 원래의 큰 스키마에 대한 위치 정보를 열이 추가된 큰 스키마에 맞춰 바꿔야 한다. {anchorName Subschema}`nil`인 경우 작은 스키마는 {lit}`[]`이고, {anchorName Subschema}`nil`은 {lit}`[]`가 {anchorTerm SubschemaAdd}`c :: bigger`의 부분 스키마라는 증거이기도 하다. {anchorName Subschema}`cons`인 경우에는 {anchorName SubschemaAdd}`smaller`의 한 열이 {anchorName SubschemaAdd}`bigger`의 어디에 있는지를 나타낸다. 새 열 {anchorName SubschemaAdd}`c`이 추가되었으므로 {anchorName HasCol}`there`로 그 열의 위치를 조정하고, 나머지 열은 재귀 호출로 조정한다.

{anchorName Subschema}`Subschema`는 두 스키마 사이의 _관계_를 정의한다고도 볼 수 있다. 타입이 {anchorTerm misc}`Subschema smaller bigger`인 식이 존재하면 쌍 {anchorTerm misc}`(smaller, bigger)`가 그 관계에 속한다는 뜻이다. 이 관계는 반사적이다. 즉 모든 스키마는 자기 자신의 부분 스키마다.

```anchor SubschemaSame
def Subschema.reflexive : (s : Schema) → Subschema s s
  | [] => .nil
  | _ :: cs => .cons .here (reflexive cs).addColumn
```


## 행 사영하기
%%%
tag := "projecting-rows"
%%%

{anchorName RowProj}`s'`가 {anchorName RowProj}`s`의 부분 스키마라는 증거가 있으면 {anchorName RowProj}`s`의 행을 {anchorName RowProj}`s'`의 행으로 사영할 수 있다. {anchorName RowProj}`s'`가 {anchorName RowProj}`s`의 부분 스키마라는 증거에는 {anchorName RowProj}`s'`의 각 열이 {anchorName RowProj}`s`의 어디에 있는지 들어 있기 때문이다. 원래 행의 알맞은 위치에서 값을 꺼내 한 열씩 {anchorName RowProj}`s'`의 새 행을 구성한다.

사영을 수행하는 함수 {anchorName RowProj}`Row.project`에는 {anchorName RowProj}`Row` 자체의 세 경우에 대응하는 분기가 있다. {anchorName RowProj}`Subschema` 인수에 담긴 각 {anchorName HasCol}`HasCol`에 {anchorName Rowget}`Row.get`을 사용해 사영한 행을 구성한다.

```anchor RowProj
def Row.project (row : Row s) : (s' : Schema) → Subschema s' s → Row s'
  | [], .nil => ()
  | [_], .cons c .nil => row.get c
  | _::_::_, .cons c cs => (row.get c, row.project _ cs)
```


# 조건과 선택
%%%
tag := "conditions-and-selection"
%%%

사영은 테이블에서 필요 없는 열을 없애지만, 질의에서는 필요 없는 행도 없앨 수 있어야 한다. 이 연산을 _선택_(selection)이라고 한다. 선택을 하려면 어떤 행을 남길지 표현할 수 있어야 한다.

예제 질의 언어에는 SQL의 {lit}`WHERE` 절에 쓸 수 있는 것과 비슷한 식이 있다. 식은 인덱스를 갖는 타입족 {anchorName DBExpr}`DBExpr`로 표현한다. 식 안에서는 데이터베이스 열을 참조할 수 있고 각 부분식은 스키마가 모두 같으므로, {anchorName DBExpr}`DBExpr`는 데이터베이스 스키마를 매개변수로 받는다. 한편 식마다 타입이 있고 그 타입은 달라질 수 있으므로 인덱스로 둔다.

```anchor DBExpr
inductive DBExpr (s : Schema) : DBType → Type where
  | col (n : String) (loc : HasCol s n t) : DBExpr s t
  | eq (e1 e2 : DBExpr s t) : DBExpr s .bool
  | lt (e1 e2 : DBExpr s .int) : DBExpr s .bool
  | and (e1 e2 : DBExpr s .bool) : DBExpr s .bool
  | const : t.asType → DBExpr s t
```
{anchorName DBExpr}`col` 생성자는 데이터베이스 열에 대한 참조를 나타낸다. {anchorName DBExpr}`eq`는 두 식의 값이 같은지 비교하고 {anchorName DBExpr}`lt`는 하나가 다른 하나보다 작은지 검사한다. {anchorName DBExpr}`and`는 불리언 논리곱이고 {anchorName DBExpr}`const`는 주어진 타입의 상수값이다.

예를 들어 {anchorName peak}`peak` 스키마에서 {lit}`elevation` 열의 값이 1000보다 크고 위치가 {anchorTerm mountainDiary}`"Denmark"`인지 검사하는 식은 다음과 같다.

```anchor tallDk
def tallInDenmark : DBExpr peak .bool :=
  .and (.lt (.const 1000) (.col "elevation" (by repeat constructor)))
       (.eq (.col "location" (by repeat constructor)) (.const "Denmark"))
```
다소 번잡하다. 특히 열을 참조할 때마다 {anchorTerm tallDk}`by repeat constructor`를 되풀이해서 써야 한다. Lean의 _매크로_(macro)를 쓰면 되풀이되는 부분을 덜어 내 식을 더 쉽게 읽을 수 있다.

```anchor cBang
macro "c!" n:term : term => `(DBExpr.col $n (by repeat constructor))
```
이 선언은 Lean에 {kw}`c!` 키워드를 추가한다. {kw}`c!` 뒤에 식이 나오면 Lean은 이를 대응하는 {anchorTerm cBang}`DBExpr.col` 생성자 호출로 바꾼다. 여기서 {anchorName cBang}`term`은 명령이나 택틱 등 다른 문법 범주와 구분해 Lean의 식을 가리킨다. Lean 매크로는 C 전처리기의 매크로와 조금 비슷하지만 언어와 더 긴밀하게 통합되어 있고 C 전처리기에서 흔히 겪는 몇몇 문제를 자동으로 피한다. 실제로는 Scheme과 Racket의 매크로와 매우 가깝다.

이 매크로로 식을 쓰면 훨씬 읽기 쉽다.

```anchor tallDkBetter
def tallInDenmark : DBExpr peak .bool :=
  .and (.lt (.const 1000) (c! "elevation"))
       (.eq (c! "location") (.const "Denmark"))
```

주어진 행에서 식의 값을 구할 때는 열 참조에 해당하는 값을 {anchorName Rowget}`Row.get`으로 꺼낸다. 나머지 식의 계산은 값에 대한 Lean 연산에 맡긴다.

```anchor DBExprEval
def DBExpr.evaluate (row : Row s) : DBExpr s t → t.asType
  | .col _ loc => row.get loc
  | .eq e1 e2  => evaluate row e1 == evaluate row e2
  | .lt e1 e2  => evaluate row e1 < evaluate row e2
  | .and e1 e2 => evaluate row e1 && evaluate row e2
  | .const v => v
```

코펜하겐 일대에서 가장 높은 언덕인 발뷔 바케(Valby Bakke)의 행에서 식을 평가하면 {anchorName misc}`false`가 나온다. 이 언덕의 해발 고도는 1km에 한참 못 미치기 때문이다.
```anchor valbybakke
#eval tallInDenmark.evaluate ("Valby Bakke", "Denmark", 31, 2023)
```
```anchorInfo valbybakke
false
```
고도가 1230m인 가상의 산에 같은 식을 적용하면 {anchorName misc}`true`가 나온다.
```anchor fakeDkBjerg
#eval tallInDenmark.evaluate ("Fictional mountain", "Denmark", 1230, 2023)
```
```anchorInfo fakeDkBjerg
true
```
미국 아이다호주에서 가장 높은 봉우리에 적용하면 {anchorName misc}`false`가 나온다. 아이다호는 덴마크에 있지 않기 때문이다.
```anchor borah
#eval tallInDenmark.evaluate ("Mount Borah", "USA", 3859, 1996)
```
```anchorInfo borah
false
```

# 질의
%%%
tag := "typed-query-language"
%%%

이 질의 언어는 관계 대수를 바탕으로 한다. 테이블 자체를 쓰는 것 외에 다음 연산자를 쓸 수 있다.
 1. 합집합은 스키마가 같은 두 식을 받아 두 질의의 결과 행들을 합친다.
 2. 차집합은 스키마가 같은 두 식을 받아 첫 번째 결과에서 두 번째 결과에 있는 행을 제거한다.
 3. 선택은 조건을 나타내는 식으로 질의의 결과 행을 걸러 낸다.
 4. 부분 스키마로 사영하면 질의 결과에서 열이 제거된다.
 5. 데카르트 곱은 한 질의의 모든 행을 다른 질의의 모든 행과 하나씩 결합한다.
 6. 질의 결과에서 열의 이름을 바꾸면 스키마가 달라진다.
 7. 질의의 모든 열 이름 앞에 지정한 이름을 붙일 수 있다.

마지막 연산자가 꼭 필요한 것은 아니지만 질의 언어를 쓰기가 더 편해진다.

이번에도 질의를 인덱스를 갖는 타입족으로 표현한다.

```anchor Query
inductive Query : Schema → Type where
  | table : Table s → Query s
  | union : Query s → Query s → Query s
  | diff : Query s → Query s → Query s
  | select : Query s → DBExpr s .bool → Query s
  | project :
    Query s → (s' : Schema) →
    Subschema s' s →
    Query s'
  | product :
    Query s1 → Query s2 →
    disjoint (s1.map Column.name) (s2.map Column.name) →
    Query (s1 ++ s2)
  | renameColumn :
    Query s → (c : HasCol s n t) → (n' : String) →
    !((s.map Column.name).contains n') →
    Query (s.renameColumn c n')
  | prefixWith :
    (n : String) → Query s →
    Query (s.map fun c => {c with name := n ++ "." ++ c.name})
```
{anchorName Query}`select` 생성자는 선택에 쓸 식이 불리언을 반환하도록 요구한다. {anchorName Query}`product` 생성자의 타입에는 {anchorName Query}`disjoint` 호출이 들어 있어 두 스키마에 같은 이름이 없음을 보장한다.

```anchor disjoint
def disjoint [BEq α] (xs ys : List α) : Bool :=
  not (xs.any ys.contains || ys.any xs.contains)
```
타입이 필요한 자리에 {anchorName misc}`Bool` 타입의 식을 쓰면 {anchorName misc}`Bool`에서 {anchorTerm misc}`Prop`로 강제 변환이 일어난다. 결정 가능한 명제를 불리언으로 볼 때는 증거가 있는 명제가 {anchorName misc}`true`에, 반증이 있는 명제가 {anchorName misc}`false`에 대응한다. 반대로 불리언을 명제로 바꿀 때는 그 식이 {anchorName misc}`true`와 같다는 명제가 된다. 이 라이브러리는 스키마를 미리 아는 문맥에서 쓰도록 설계했으므로 이 명제는 {kw}`by simp`으로 증명할 수 있다. 마찬가지로 {anchorName renameColumn}`renameColumn` 생성자는 스키마에 새 이름이 아직 없는지 확인한다. 그런 다음 보조 함수 {anchorName renameColumn}`Schema.renameColumn`을 써서 {anchorName HasCol}`HasCol` 포인터가 가리키는 열의 이름을 바꾼다.

```anchor renameColumn
def Schema.renameColumn : (s : Schema) → HasCol s n t → String → Schema
  | c :: cs, .here, n' => {c with name := n'} :: cs
  | c :: cs, .there next, n' => c :: renameColumn cs next n'
```

# 질의 실행하기
%%%
tag := "executing-queries"
%%%

질의를 실행하려면 몇 가지 보조 함수가 필요하다. 질의의 결과는 테이블이므로 질의 언어의 각 연산에 대응하는 동작을 테이블에 대해 구현해야 한다.

## 데카르트 곱
%%%
tag := "executing-cartesian-product"
%%%

두 테이블의 데카르트 곱을 구하려면 첫 번째 테이블의 각 행에 두 번째 테이블의 각 행을 이어 붙인다. 먼저 {anchorName Row}`Row`의 구조상 행에 열 하나를 더할 때도 스키마에 패턴 매칭해 결과가 값 하나인지 튜플인지 구별해야 한다. 자주 쓰는 연산이므로 패턴 매칭을 보조 함수로 빼 두면 편리하다.

```anchor addVal
def addVal (v : c.contains.asType) (row : Row s) : Row (c :: s) :=
  match s, row with
  | [], () => v
  | c' :: cs, v' => (v, v')
```
두 행을 이어 붙이는 함수는 첫 번째 스키마와 첫 번째 행의 구조를 함께 따라 재귀 호출한다. 행의 구조가 스키마의 구조와 보조를 맞춰 달라지기 때문이다. 첫 번째 행이 비었으면 두 번째 행을 반환한다. 첫 번째 행에 열이 하나뿐이면 그 값을 두 번째 행 앞에 붙인다. 열이 여러 개라면 첫 열의 값을, 나머지 부분에 대한 재귀 호출 결과 앞에 붙인다.

```anchor RowAppend
def Row.append (r1 : Row s1) (r2 : Row s2) : Row (s1 ++ s2) :=
  match s1, r1 with
  | [], () => r2
  | [_], v => addVal v r2
  | _::_::_, (v, r') => (v, r'.append r2)
```

표준 라이브러리의 {anchorName ListFlatMap}`List.flatMap`은 리스트를 반환하는 함수를 입력 리스트의 모든 원소에 적용한 뒤, 그 결과 리스트들을 순서대로 이어 붙여 반환한다.

```anchor ListFlatMap
def List.flatMap (f : α → List β) : (xs : List α) → List β
  | [] => []
  | x :: xs => f x ++ xs.flatMap f
```
타입 시그니처를 보면 {anchorName ListFlatMap}`List.flatMap`으로 {anchorTerm ListMonad}`Monad List` 인스턴스를 구현할 수 있을 듯하다. 실제로 {anchorTerm ListMonad}`pure x := [x]`와 {anchorName ListFlatMap}`List.flatMap`을 조합하면 모나드가 되지만, 그리 유용한 {anchorName ListMonad}`Monad` 인스턴스는 아니다. {anchorName ListMonad}`List` 모나드는 사용자가 몇 개의 값을 요청할 기회가 생기기도 전에 탐색 공간의 가능한 경로를 _모두_ 탐색해 두는 {anchorName Many (module:=Examples.Monads.Many)}`Many`의 변형이라고 볼 수 있다. 이런 성능 문제 때문에 보통 {anchorName ListMonad}`List`의 {anchorName ListMonad}`Monad` 인스턴스를 정의하는 것은 좋은 생각이 아니다. 하지만 여기서 만드는 질의 언어에는 반환할 결과 수를 제한하는 연산자가 없으므로 가능한 조합을 전부 만드는 것이 바로 원하는 동작이다.

```anchor TableCartProd
def Table.cartesianProduct (table1 : Table s1) (table2 : Table s2) :
    Table (s1 ++ s2) :=
  table1.flatMap fun r1 => table2.map r1.append
```

{anchorName ListProduct (module:=Examples.DependentTypes.Finite)}`List.product`에서처럼 항등 모나드 안에서 가변 변수를 쓰는 반복문으로 구현할 수도 있다.

```anchor TableCartProdOther
def Table.cartesianProduct (table1 : Table s1) (table2 : Table s2) :
    Table (s1 ++ s2) := Id.run do
  let mut out : Table (s1 ++ s2) := []
  for r1 in table1 do
    for r2 in table2 do
      out := (r1.append r2) :: out
  pure out.reverse
```


## 차집합
%%%
tag := "executing-difference"
%%%

테이블에서 원하지 않는 행을 제거할 때는 {anchorName misc}`List.filter`를 쓸 수 있다. 이 함수는 리스트와 {anchorName misc}`Bool` 값을 반환하는 함수를 인수로 받아, 함수가 {anchorName misc}`true`를 반환한 원소만 담은 새 리스트를 반환한다. 예를 들어 다음 식을
```anchorTerm filterA
["Willamette", "Columbia", "Sandy", "Deschutes"].filter (·.length > 8)
```
평가하면 아래와 같은 결과가 나온다.
```anchorTerm filterA
["Willamette", "Deschutes"]
```
{anchorTerm filterA}`"Columbia"`와 {anchorTerm filterA}`"Sandy"`는 길이가 {anchorTerm filterA}`8` 이하이기 때문이다. 한 테이블에 들어 있는 원소들을 다른 테이블에서 제거하는 일은 보조 함수 {anchorName ListWithout}`List.without`으로 구현할 수 있다.

```anchor ListWithout
def List.without [BEq α] (source banned : List α) : List α :=
  source.filter fun r => !(banned.contains r)
```
질의를 해석할 때 이 함수를 {anchorName Row}`Row`의 {anchorName BEqDBType}`BEq` 인스턴스와 함께 쓴다.

## 열 이름 바꾸기
%%%
tag := "executing-renaming-columns"
%%%
행에서 열 이름을 바꾸는 재귀 함수는 원하는 열을 찾을 때까지 행을 따라간다. 그 열에 도달하면 원래 열의 값을 새 이름의 열에 그대로 담는다.

```anchor renameRow
def Row.rename (c : HasCol s n t) (row : Row s) :
    Row (s.renameColumn c n') :=
  match s, row, c with
  | [_], v, .here => v
  | _::_::_, (v, r), .here => (v, r)
  | _::_::_, (v, r), .there next => addVal v (r.rename next)
```
이 함수는 인수의 _타입_을 바꾸지만 반환값에 담긴 데이터는 원래 인수와 정확히 같다. 실행 시점에서 보면 {anchorName renameRow}`Row.rename`은 느린 항등 함수일 뿐이다. 인덱스를 갖는 타입족으로 프로그래밍할 때 성능이 중요하다면 이런 연산이 걸림돌이 될 수 있다. ‘인덱스만 다시 붙이는’ 함수를 없애려면 설계에 상당히 신경 써야 하며, 그렇게 만든 설계는 작은 변화에도 깨지기 쉽다.

## 열 이름에 접두어 붙이기
%%%
tag := "executing-prefixing-column-names"
%%%

열 이름에 접두어를 붙이는 일은 열의 이름을 바꾸는 것과 매우 비슷하다. 다만 {anchorName prefixRow}`prefixRow`는 원하는 열에 도달하면 반환하는 대신 모든 열을 처리해야 한다.

```anchor prefixRow
def prefixRow (row : Row s) :
    Row (s.map fun c => {c with name := n ++ "." ++ c.name}) :=
  match s, row with
  | [], _ => ()
  | [_], v => v
  | _::_::_, (v, r) => (v, prefixRow r)
```
이 함수를 {anchorName misc}`List.map`과 함께 쓰면 테이블의 모든 행에서 열 이름에 접두어를 붙일 수 있다. 이번에도 함수가 필요한 이유는 값의 타입을 바꾸기 위해서일 뿐이다.

## 질의 실행 함수 완성하기
%%%
tag := "query-exec-runner"
%%%

이제 보조 함수를 모두 정의했으므로 짧은 재귀 함수 하나로 질의를 실행할 수 있다.

```anchor QueryExec
def Query.exec : Query s → Table s
  | .table t => t
  | .union q1 q2 => exec q1 ++ exec q2
  | .diff q1 q2 => exec q1 |>.without (exec q2)
  | .select q e => exec q |>.filter e.evaluate
  | .project q _ sub => exec q |>.map (·.project _ sub)
  | .product q1 q2 _ => exec q1 |>.cartesianProduct (exec q2)
  | .renameColumn q c _ _ => exec q |>.map (·.rename c)
  | .prefixWith _ q => exec q |>.map prefixRow
```
생성자의 인수 중에는 실행 중에 쓰이지 않는 것도 있다. 특히 생성자 {anchorName Query}`project`와 함수 {anchorName RowProj}`Row.project`는 둘 다 작은 스키마를 명시적 인수로 받는다. 하지만 작은 스키마가 큰 스키마의 부분 스키마라는 _증거_의 타입에 정보가 충분해서 Lean이 해당 인수를 자동으로 채울 수 있다. 마찬가지로 {anchorName Query}`product` 생성자에서는 두 테이블의 열 이름이 겹치지 않는다는 증거를 요구하지만 {anchorName TableCartProd}`Table.cartesianProduct`에는 이 증거가 필요 없다. 이처럼 의존 타입을 쓰면 프로그래머를 대신해 Lean이 인수를 채워 줄 기회가 많다.

질의 결과에는 점 표기법으로 {lit}`Table`와 {lit}`List` 양쪽 이름 공간에 정의된 함수를 호출할 수 있다. {anchorName misc}`List.map`, {anchorName misc}`List.filter`, {anchorName TableCartProd}`Table.cartesianProduct`가 그 예다. {anchorName Table}`Table`을 {kw}`abbrev`로 정의했기 때문에 가능한 일이다. 타입 클래스 탐색에서처럼 점 표기법에서도 {kw}`abbrev`로 만든 정의를 펼쳐 그 안을 볼 수 있다.

{anchorName Query}`select`의 구현도 무척 간결하다. 질의 {anchorName selectCase}`q`를 실행한 다음 {anchorName misc}`List.filter`로 식을 만족하지 않는 행을 걸러 낸다. {anchorName misc}`List.filter`는 {anchorTerm Table}`Row s`에서 {anchorName misc}`Bool`로 가는 함수를 기대하지만 {anchorName DBExprEval}`DBExpr.evaluate`의 타입은 {anchorTerm DBExprEvalType}`Row s → DBExpr s t → t.asType`이다. 그런데 {anchorName Query}`select` 생성자의 타입에 따르면 식의 타입이 {anchorTerm Query}`DBExpr s .bool`여야 하므로, 이 문맥에서 {anchorTerm DBExprEvalType}`t.asType`는 실제로 {anchorName misc}`Bool`이다.

해발 고도 500미터가 넘는 모든 봉우리의 높이를 구하는 질의는 다음과 같이 쓸 수 있다.

```anchor Query1
open Query in
def example1 :=
  table mountainDiary |>.select
  (.lt (.const 500) (c! "elevation")) |>.project
  [⟨"elevation", .int⟩] (by repeat constructor)
```

실행하면 예상한 대로 정수의 리스트가 나온다.
```anchor Query1Exec
#eval example1.exec
```
```anchorInfo Query1Exec
[3637, 1519, 2549]
```

관광 일정을 짤 때는 같은 지역에 있는 봉우리와 폭포를 모두 짝지어 보고 싶을 수 있다. 두 테이블의 데카르트 곱을 구하고, 그중 위치가 같은 행만 선택한 뒤 이름 열들에 사영하면 된다.

```anchor Query2
open Query in
def example2 :=
  let mountain := table mountainDiary |>.prefixWith "mountain"
  let waterfall := table waterfallDiary |>.prefixWith "waterfall"
  mountain.product waterfall (by decide)
    |>.select (.eq (c! "mountain.location") (c! "waterfall.location"))
    |>.project [⟨"mountain.name", .string⟩, ⟨"waterfall.name", .string⟩]
      (by repeat constructor)
```
예제 데이터에는 미국의 폭포만 있으므로 질의를 실행하면 미국에 있는 봉우리와 폭포의 쌍이 나온다.
```anchor Query2Exec
#eval example2.exec
```
```anchorInfo Query2Exec
[("Mount Nebo", "Multnomah Falls"), ("Mount Nebo", "Shoshone Falls"), ("Moscow Mountain", "Multnomah Falls"),
  ("Moscow Mountain", "Shoshone Falls"), ("Mount St. Helens", "Multnomah Falls"),
  ("Mount St. Helens", "Shoshone Falls")]
```

## 자주 만나는 오류
%%%
tag := "typed-queries-error-messages"
%%%


{anchorName Query}`Query`의 정의만으로 여러 오류를 막을 수 있다. 예를 들어 {anchorTerm Query2}`"mountain.location"`에서 앞에 붙인 한정 이름을 빠뜨리면 컴파일 시점에 오류가 발생하고, 문제가 있는 열 참조 {anchorTerm QueryOops1}`c! "location"`가 강조된다.
```anchor QueryOops1
open Query in
def example2 :=
  let mountains := table mountainDiary |>.prefixWith "mountain"
  let waterfalls := table waterfallDiary |>.prefixWith "waterfall"
  mountains.product waterfalls (by simp)
    |>.select (.eq (c! "location") (c! "waterfall.location"))
    |>.project [⟨"mountain.name", .string⟩, ⟨"waterfall.name", .string⟩]
      (by repeat constructor)
```
문제의 위치를 콕 집어 준다는 점은 훌륭하다! 다만 메시지의 내용만으로는 어떻게 고쳐야 할지 알아내기가 꽤 어렵다.
```anchorError QueryOops1
unsolved goals
mountains : Query (List.map (fun c => { name := "mountain" ++ "." ++ c.name, contains := c.contains }) peak) := ⋯
waterfalls : Query (List.map (fun c => { name := "waterfall" ++ "." ++ c.name, contains := c.contains }) waterfall) := ⋯
⊢ HasCol (List.map (fun c => { name := "waterfall" ++ "." ++ c.name, contains := c.contains }) []) "location" ?m.31
```

마찬가지로 두 테이블의 열 이름에 접두어를 붙이지 않으면, 두 스키마의 이름이 겹치지 않는다는 증거를 제공해야 할 {kw}`by decide`에서 오류가 발생한다.
```anchor QueryOops2
open Query in
def example2 :=
  let mountains := table mountainDiary
  let waterfalls := table waterfallDiary
  mountains.product waterfalls (by decide)
    |>.select (.eq (c! "mountain.location") (c! "waterfall.location"))
    |>.project [⟨"mountain.name", .string⟩, ⟨"waterfall.name", .string⟩]
      (by repeat constructor)
```
이번 오류 메시지는 원인을 파악하는 데 좀 더 도움이 된다.
```anchorError QueryOops2
Tactic `decide` proved that the proposition
  disjoint (List.map Column.name peak) (List.map Column.name waterfall) = true
is false
```

Lean의 매크로 시스템은 질의를 편리하게 쓰는 구문뿐 아니라 알아보기 쉬운 오류 메시지를 구현하는 데 필요한 기능도 갖추고 있다. 다만 Lean 매크로로 언어를 구현하는 방법까지 설명하는 것은 이 책의 범위를 벗어난다. {anchorName Query}`Query` 같은 타입족은 타입 검사를 갖춘 데이터베이스 라이브러리의 내부를 구현하는 데 알맞다. 사용자에게 보여 줄 인터페이스는 따로 마련하는 편이 좋다.

# 연습문제
%%%
tag := "typed-query-exercises"
%%%

## 날짜
%%%
tag := "Functional-Programming-in-Lean--Programming-with-Dependent-Types--Worked-Example___-Typed-Queries--Exercises--Dates"
%%%

날짜를 나타내는 구조체를 정의하라. {anchorName DBExpr}`DBType` 유니버스에 추가하고 그에 맞게 나머지 코드를 고쳐라. 필요하다고 생각하는 {anchorName DBExpr}`DBExpr` 생성자도 추가하라.

## 널 허용 타입
%%%
tag := "Functional-Programming-in-Lean--Programming-with-Dependent-Types--Worked-Example___-Typed-Queries--Exercises--Nullable-Types"
%%%

데이터베이스 타입을 다음 구조체로 표현해 질의 언어에서 널을 허용하는 열을 지원하도록 하라.
```anchor nullable
structure NDBType where
  underlying : DBType
  nullable : Bool

abbrev NDBType.asType (t : NDBType) : Type :=
  if t.nullable then
    Option t.underlying.asType
  else
    t.underlying.asType
```

{anchorName Schema}`Column`과 {anchorName DBExpr}`DBExpr`에서 {anchorName DBExpr}`DBType` 대신 이 타입을 써라. SQL에서 {lit}`NULL`과 비교 연산자를 다루는 규칙을 찾아보고, 이를 바탕으로 {anchorName DBExpr}`DBExpr` 생성자들의 타입을 정하라.

## 택틱 실험하기
%%%
tag := "Functional-Programming-in-Lean--Programming-with-Dependent-Types--Worked-Example___-Typed-Queries--Exercises--Experimenting-with-Tactics"
%%%


Lean에 {kw}`by repeat constructor`로 다음 타입들의 값을 찾게 하면 어떤 결과가 나오는가? 각각 그런 결과가 나오는 이유를 설명하라.
 * {anchorName Naturals}`Nat`
 * {anchorTerm misc}`List Nat`
 * {anchorTerm misc}`Vect Nat 4`

 * {anchorTerm misc}`Row []`
 * {anchorTerm misc}`Row [⟨"price", .int⟩]`
 * {anchorTerm misc}`Row peak`
 * {anchorTerm misc}`HasCol [⟨"price", .int⟩, ⟨"price", .int⟩] "price" .int`
