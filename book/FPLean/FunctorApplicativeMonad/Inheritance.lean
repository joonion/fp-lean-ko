module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "구조체와 상속" =>
%%%
tag := "structure-inheritance"
file := "Structures-and-Inheritance"
%%%

{anchorName ApplicativeLaws}`Functor`, {anchorName ApplicativeLaws}`Applicative`, {anchorName ApplicativeLaws}`Monad`의 정의를 온전히 이해하려면 Lean의 기능을 하나 더 알아야 한다. 바로 *구조체 상속*(structure inheritance)이다. 구조체를 상속하면 다른 구조체 타입의 인터페이스를 그대로 제공하면서 필드를 더 둘 수 있다. 분류 관계가 뚜렷한 개념을 모델링할 때 유용하다. 예를 들어 신화 속 생물을 모델링해 보자. 덩치가 큰 생물도 있고 작은 생물도 있다.

```anchor MythicalCreature
structure MythicalCreature where
  large : Bool
deriving Repr
```
내부적으로 {anchorName MythicalCreature}`MythicalCreature` 구조체를 정의하면 {anchorName MythicalCreatureMore}`mk`라는 생성자가 하나뿐인 귀납적 타입이 생긴다.
```anchor MythicalCreatureMk
#check MythicalCreature.mk
```
```anchorInfo MythicalCreatureMk
MythicalCreature.mk (large : Bool) : MythicalCreature
```
마찬가지로 생성자에서 실제 필드값을 꺼내는 함수 {anchorName MythicalCreatureLarge}`MythicalCreature.large`도 생긴다.
```anchor MythicalCreatureLarge
#check MythicalCreature.large
```
```anchorInfo MythicalCreatureLarge
MythicalCreature.large (self : MythicalCreature) : Bool
```

대부분의 옛이야기에서 괴물에게는 쓰러뜨릴 방법이 있다. 괴물을 설명하려면 덩치가 큰지와 함께 이 정보도 담아야 한다.

```anchor Monster
structure Monster extends MythicalCreature where
  vulnerability : String
deriving Repr
```
선언 첫 줄의 {anchorTerm Monster}`extends MythicalCreature`는 모든 괴물이 신화 속 생물이기도 하다는 뜻이다. {anchorName Monster}`Monster` 값을 정의하려면 {anchorName Monster}`MythicalCreature`의 필드와 {anchorName Monster}`Monster`의 필드를 모두 채워야 한다. 트롤은 햇빛에 약하고 덩치가 큰 괴물이다.

```anchor troll
def troll : Monster where
  large := true
  vulnerability := "sunlight"
```

내부적으로 Lean은 한 구조체가 다른 구조체를 포함하는 방식으로 상속을 구현한다. 생성자 {anchorName MonsterMk}`Monster.mk`는 {anchorName Monster}`MythicalCreature` 값을 인수로 받는다.
```anchor MonsterMk
#check Monster.mk
```
```anchorInfo MonsterMk
Monster.mk (toMythicalCreature : MythicalCreature) (vulnerability : String) : Monster
```
새로 추가한 각 필드의 값을 꺼내는 함수 외에도 타입이 {anchorTerm MonsterToCreature}`Monster → MythicalCreature`인 함수 {anchorTerm MonsterToCreature}`Monster.toMythicalCreature`가 생긴다. 이 함수로 괴물 안에 들어 있는 생물 값을 꺼낼 수 있다.

Lean에서 상속 계층을 따라 위로 올라가는 동작은 객체 지향 언어의 업캐스팅과 다르다. 업캐스팅 연산자는 파생 클래스의 값을 부모 클래스의 인스턴스로 취급하되, 값 자체의 정체성과 구조는 보존한다. Lean에서는 상속 계층을 올라가면 실제로 정보가 사라진다. {anchorTerm evalTrollCast}`troll.toMythicalCreature`를 평가한 결과를 보자.
```anchor evalTrollCast
#eval troll.toMythicalCreature
```
```anchorInfo evalTrollCast
{ large := true }
```
{anchorName MythicalCreature}`MythicalCreature`의 필드만 남았다.


{kw}`where` 구문처럼 필드 이름을 쓰는 중괄호 표기법도 구조체 상속과 함께 쓸 수 있다.

```anchor troll2
def troll : Monster := {large := true, vulnerability := "sunlight"}
```
반면 생성자를 직접 호출하는 익명 꺾쇠괄호 표기법을 쓰면 내부 구조가 드러난다.
```anchor wrongTroll1
def troll : Monster := ⟨true, "sunlight"⟩
```
```anchorError wrongTroll1
Application type mismatch: The argument
  true
has type
  Bool
but is expected to have type
  MythicalCreature
in the application
  Monster.mk true
```
{anchorName troll3}`true`에 {anchorName MythicalCreatureMk}`MythicalCreature.mk`를 적용하려면 꺾쇠괄호를 한 겹 더 써야 한다.

```anchor troll3
def troll : Monster := ⟨⟨true⟩, "sunlight"⟩
```


Lean의 점 표기법은 상속 관계도 고려한다. 기존의 {anchorName trollLargeNoDot}`MythicalCreature.large`를 {anchorName Monster}`Monster` 값에 쓸 수 있는 것은 Lean이 {anchorName trollLargeNoDot}`MythicalCreature.large` 호출 앞에 {anchorTerm MonsterToCreature}`Monster.toMythicalCreature` 호출을 자동으로 넣기 때문이다. 이 동작은 점 표기법을 쓸 때만 일어난다. 보통의 함수 호출 구문으로 필드 조회 함수를 적용하면 타입 오류가 난다.
```anchor trollLargeNoDot
#eval MythicalCreature.large troll
```
```anchorError trollLargeNoDot
Application type mismatch: The argument
  troll
has type
  Monster
but is expected to have type
  MythicalCreature
in the application
  MythicalCreature.large troll
```
사용자가 정의한 함수에서도 점 표기법은 상속 관계를 고려한다. 덩치가 크지 않은 생물을 작은 생물이라고 정의해 보자.

```anchor small
def MythicalCreature.small (c : MythicalCreature) : Bool := !c.large
```
{anchorTerm smallTroll}`troll.small`를 평가하면 {anchorTerm smallTroll}`false`가 나오지만 {anchorTerm smallTrollWrong}`MythicalCreature.small troll`를 평가하려고 하면 다음 오류가 난다.
```anchorError smallTrollWrong
Application type mismatch: The argument
  troll
has type
  Monster
but is expected to have type
  MythicalCreature
in the application
  MythicalCreature.small troll
```

# 다중 상속
%%%
tag := "multiple-structure-inheritance"
%%%

도우미는 알맞은 대가를 받으면 도움을 주는 신화 속 생물이다.

```anchor Helper
structure Helper extends MythicalCreature where
  assistance : String
  payment : String
deriving Repr
```
예를 들어 _니세_(nisse)는 작은 요정의 일종으로, 맛있는 죽을 대접하면 집안일을 도와준다고 한다.

```anchor elf
def nisse : Helper where
  large := false
  assistance := "household tasks"
  payment := "porridge"
```

트롤도 길들이면 훌륭한 도우미가 된다. 하룻밤에 밭 하나를 통째로 갈 만큼 힘이 세지만, 모형 염소를 줘야 제 처지에 만족한다. 괴물 도우미는 괴물이면서 도우미이기도 하다.

```anchor MonstrousAssistant
structure MonstrousAssistant extends Monster, Helper where
deriving Repr
```
이 구조체 타입의 값을 만들려면 두 부모 구조체의 필드를 모두 채워야 한다.

```anchor domesticatedTroll
def domesticatedTroll : MonstrousAssistant where
  large := true
  assistance := "heavy labor"
  payment := "toy goats"
  vulnerability := "sunlight"
```

두 부모 구조체는 모두 {anchorName MythicalCreature}`MythicalCreature`를 확장한다. 다중 상속을 단순하게 구현하면 ‘다이아몬드 문제’가 생긴다. 주어진 {anchorName MonstrousAssistant}`MonstrousAssistant`에서 어느 경로로 {anchorName MythicalCreature}`large`에 접근해야 하는지가 모호해지는 것이다. {lit}`large`를 안쪽의 {anchorName Monster}`Monster`에서 꺼내야 할까, 아니면 {anchorName Helper}`Helper`에서 꺼내야 할까? Lean은 공통 조상 구조체에 이르는 경로 중 먼저 명시한 경로를 따른다. 새 구조체에 두 부모를 모두 그대로 넣지 않고, 나머지 부모에서 추가로 필요한 필드만 복사한다.

{anchorName MonstrousAssistant}`MonstrousAssistant` 생성자의 시그니처에서 이를 확인할 수 있다.
```anchor checkMonstrousAssistantMk
#check MonstrousAssistant.mk
```
```anchorInfo checkMonstrousAssistantMk
MonstrousAssistant.mk (toMonster : Monster) (assistance payment : String) : MonstrousAssistant
```
이 생성자는 {anchorName Monster}`Monster` 값 하나와 {anchorName Helper}`Helper`가 {anchorName MythicalCreature}`MythicalCreature`에 새로 더한 필드 두 개를 인수로 받는다. 마찬가지로 {anchorName MonstrousAssistantMore}`MonstrousAssistant.toMonster`는 생성자에서 {anchorName Monster}`Monster` 값을 꺼내기만 하면 되지만 {anchorName printMonstrousAssistantToHelper}`MonstrousAssistant.toHelper`에는 꺼내 올 {anchorName Helper}`Helper` 값이 없다. {kw}`#print` 명령으로 구현을 확인해 보자.
```anchor printMonstrousAssistantToHelper
#print MonstrousAssistant.toHelper
```
```anchorInfo printMonstrousAssistantToHelper
@[reducible] def MonstrousAssistant.toHelper : MonstrousAssistant → Helper :=
fun self => { toMythicalCreature := self.toMythicalCreature, assistance := self.assistance, payment := self.payment }
```
이 함수는 {anchorName MonstrousAssistant}`MonstrousAssistant`의 필드로 {anchorName Helper}`Helper` 값을 만든다. {lit}`@[reducible]` 속성은 {kw}`abbrev`로 정의했을 때와 같은 효과를 낸다.

## 기본값 선언
%%%
tag := "inheritance-defaults"
%%%

다른 구조체를 상속할 때 자식 구조체의 필드를 이용해 부모 구조체 필드의 기본값을 정할 수 있다. 생물의 크기를 단순히 크다거나 크지 않다고 하는 것보다 구체적으로 나타내고 싶다면 크기를 나타내는 전용 데이터 타입과 상속을 함께 쓰면 된다. 다음 구조체에서는 {anchorName SizedCreature}`size` 필드의 값으로 {anchorName MythicalCreature}`large` 필드를 계산한다.

```anchor SizedCreature
inductive Size where
  | small
  | medium
  | large
deriving BEq

structure SizedCreature extends MythicalCreature where
  size : Size
  large := size == Size.large
```
그러나 이렇게 정한 값은 어디까지나 기본값이다. C#이나 Scala의 속성 상속과 달리 자식 구조체에 적은 정의는 {anchorName MythicalCreature}`large`에 값을 따로 지정하지 않았을 때만 쓰이므로 앞뒤가 맞지 않는 결과도 나올 수 있다.

```anchor nonsenseCreature
def nonsenseCreature : SizedCreature where
  large := false
  size := .large
```
자식 구조체의 정보가 부모 구조체의 정보와 어긋나면 안 될 때는 몇 가지 방법이 있다.

 1. {anchorName SizedCreature}`BEq`와 {anchorName MonstrousAssistantMore}`Hashable`에서처럼 두 값이 지켜야 할 관계를 문서에 적는다.
 2. 필드 사이에 알맞은 관계가 성립한다는 명제를 정의하고, 그 관계가 중요한 곳에서는 명제가 참이라는 증거를 요구하도록 API를 설계한다.
 3. 아예 상속을 쓰지 않는다.

두 번째 방법은 다음과 같이 구현할 수 있다.

```anchor sizesMatch
abbrev SizesMatch (sc : SizedCreature) : Prop :=
  sc.large = (sc.size == Size.large)
```
등호 하나는 두 값이 같다는 _명제_를 나타내고, 등호 두 개는 두 값이 같은지 검사해 {anchorName MythicalCreature}`Bool` 값을 반환하는 함수를 나타낸다. {anchorName sizesMatch}`SizesMatch`를 {kw}`abbrev`로 정의한 이유는 증명에서 정의가 자동으로 펼쳐져야 {tactic}`decide`가 증명할 등식을 볼 수 있기 때문이다.

_훌드레_(huldre)는 중간 크기의 신화 속 생물로, 사람과 크기가 같다. {anchorName huldresize}`huldre`의 크기를 나타내는 두 필드는 서로 일치한다.

```anchor huldresize
def huldre : SizedCreature where
  size := .medium

example : SizesMatch huldre := by
  decide
```


## 타입 클래스 상속
%%%
tag := "type-class-inheritance"
%%%

내부적으로 타입 클래스는 구조체다. 새 타입 클래스를 정의하면 새 구조체가 생기고, 인스턴스를 정의하면 그 구조체 타입의 값이 생긴다. Lean은 요청을 받았을 때 인스턴스를 찾을 수 있도록 이 정보를 내부 표에 등록한다. 따라서 타입 클래스도 다른 타입 클래스를 상속할 수 있다.

타입 클래스 상속은 구조체 상속과 똑같은 언어 기능을 쓰므로 다중 상속, 부모 타입의 메서드에 대한 기본 구현, 다이아몬드 모양의 상속 경로를 자동으로 합치는 기능을 모두 지원한다. Java, C#, Kotlin에서 여러 인터페이스를 상속하면 유용한 상황에 Lean에서도 이 기능을 쓸 수 있다. 타입 클래스의 상속 계층을 세심하게 설계하면 두 가지 이점을 함께 누린다. 각각 독립적으로 구현할 수 있는 세분된 추상화를 갖추고, 더 크고 일반적인 추상화가 주어졌을 때는 거기서 이들 추상화를 자동으로 얻을 수 있다.
