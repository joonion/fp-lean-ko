module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true


#doc (Manual) "그 밖의 편의 기능" =>
%%%
file := "Additional-Conveniences"
tag := "type-class-conveniences"
%%%

# 인스턴스에 생성자 구문 쓰기
%%%
tag := "instance-constructor-syntax"
%%%

내부적으로 타입 클래스는 구조체 타입이고 인스턴스는 그 타입의 값이다.
차이는 Lean이 어떤 매개변수가 출력 매개변수인지 등 클래스에 대한 추가 정보를 저장하고, 인스턴스를 탐색할 수 있도록 등록한다는 것뿐이다.
구조체 값은 보통 {lit}`⟨...⟩` 구문이나 중괄호 안에 필드를 적는 구문으로 정의하고 인스턴스는 보통 {kw}`where`를 써서 정의하지만, 어느 쪽에나 이 구문들을 모두 쓸 수 있다.

:::paragraph
예를 들어 임업용 애플리케이션에서 나무를 다음과 같이 나타낼 수 있다.

```anchor trees
structure Tree : Type where
  latinName : String
  commonNames : List String

def oak : Tree :=
  ⟨"Quercus robur", ["common oak", "European oak"]⟩

def birch : Tree :=
  { latinName := "Betula pendula",
    commonNames := ["silver birch", "warty birch"]
  }

def sloe : Tree where
  latinName := "Prunus spinosa"
  commonNames := ["sloe", "blackthorn"]
```
세 가지 표기는 모두 동등하다.
:::

:::paragraph
타입 클래스의 인스턴스도 세 가지 구문으로 정의할 수 있다.

```anchor Display
class Display (α : Type) where
  displayName : α → String

instance : Display Tree :=
  ⟨Tree.latinName⟩

instance : Display Tree :=
  { displayName := Tree.latinName }

instance : Display Tree where
  displayName t := t.latinName
```

인스턴스에는 주로 {kw}`where` 구문을 쓰고 구조체에는 보통 중괄호나 {kw}`where` 구문을 쓴다.
구조체가 이름 붙은 필드를 가진 튜플과 비슷하고 지금은 필드의 이름이 중요하지 않다는 점을 드러낼 때는 {lit}`⟨...⟩` 구문이 유용하다.
상황에 따라 다른 표기가 알맞을 때도 있다.
특히 라이브러리에서 인스턴스 값을 만드는 함수를 제공한다면 인스턴스 선언의 {lit}`:=` 뒤에서 그 함수를 호출하는 방법이 가장 간단하다.
:::

# 예제 선언
%%%
tag := "example-command"
%%%

Lean 코드를 시험할 때는 {kw}`#eval`이나 {kw}`#check` 명령보다 정의를 쓰는 것이 더 편리할 때가 있다.
첫째, 정의는 출력을 내지 않으므로 독자가 눈여겨볼 출력에 집중하기 좋다.
둘째, 대부분의 Lean 프로그램은 타입 시그니처부터 적는 편이 작성하기 쉽다. 본문을 쓰는 동안 Lean이 더 많이 도와줄 수 있고 오류 메시지도 더 유용해지기 때문이다. 반면 {kw}`#eval`과 {kw}`#check`은 주어진 식에서 Lean이 타입을 알아낼 수 있을 때 가장 쓰기 쉽다.
셋째, 함수처럼 타입에 {moduleName}`ToString`이나 {moduleName}`Repr` 인스턴스가 없는 식은 {kw}`#eval`로 값을 출력할 수 없다.
마지막으로 여러 단계로 이루어진 {kw}`do` 블록이나 {kw}`let` 식처럼 여러 줄짜리 구문을 {kw}`#eval`이나 {kw}`#check`에서 타입 명시와 함께 쓰려면 어느 범위에 괄호를 쳐야 할지 예상하기 어려울 수 있다.

:::paragraph
Lean에서는 이런 불편을 피하기 위해 소스 파일에서 예제를 명시적으로 선언할 수 있다.
예제는 이름 없는 정의와 같다.
가령 코펜하겐의 녹지에서 흔히 볼 수 있는 새들을 비어 있지 않은 리스트로 다음과 같이 적을 수 있다.

```anchor birdExample
example : NonEmptyList String :=
  { head := "Sparrow",
    tail := ["Duck", "Swan", "Magpie", "Eurasian coot", "Crow"]
  }
```
:::

:::paragraph
예제에서도 인수를 받아 함수를 정의할 수 있다.

```anchor commAdd
example (n : Nat) (k : Nat) : Bool :=
  n + k == k + n
```
이렇게 하면 내부적으로 함수가 생기지만 이름이 없으므로 그 함수를 호출할 수는 없다.
그래도 어떤 타입의 임의의 값이나 미지의 값에 대해 라이브러리를 어떻게 쓰는지 보여 주는 데 유용하다.
소스 파일에 {kw}`example` 선언을 쓸 때는 이 예제가 라이브러리의 어떤 개념을 어떻게 보여 주는지 주석을 곁들이는 것이 좋다.
:::
