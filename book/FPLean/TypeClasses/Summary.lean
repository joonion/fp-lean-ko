module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"


set_option pp.rawOnError true

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag :="type-classes-summary"
%%%

# 타입 클래스와 오버로딩
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Summary--Type-Classes-and-Overloading"
%%%

Lean은 타입 클래스를 써서 함수와 연산자를 오버로딩한다.
다형적 함수는 여러 타입에 쓸 수 있고, 어느 타입을 주더라도 같은 방식으로 동작한다.
예를 들어 두 리스트를 이어 붙이는 다형적 함수는 원소 타입에 관계없이 쓸 수 있지만, 원소가 어떤 타입인지에 따라 다르게 동작할 수는 없다.
타입 클래스로 오버로딩한 연산 역시 여러 타입에 사용할 수 있다. 다만 각 타입에 맞게 연산을 따로 구현하므로 어떤 타입을 주느냐에 따라 동작이 달라질 수 있다.

_타입 클래스_는 이름과 매개변수, 그리고 타입이 명시된 이름들을 모은 본문으로 이루어진다.
클래스 이름으로 오버로딩할 연산들을 가리키고, 매개변수로는 정의의 어느 부분을 달리할 수 있는지 정한다. 본문에는 각 연산의 이름과 타입 시그니처를 적는다.
오버로딩할 수 있는 각 연산을 그 타입 클래스의 {termAnchor "--tech-term-method"}[]{deftech (key := "method")}[_메서드_]라고 한다.
클래스는 일부 메서드에 대해 다른 메서드를 활용한 기본 구현을 제공할 수 있다. 그러면 인스턴스를 작성하는 사람이 필요하지 않은 구현까지 일일이 정의하지 않아도 된다.

타입 클래스의 {termAnchor "--tech-term-instance"}[]{deftech (key := "instance")}[_인스턴스_]는 주어진 매개변수에 맞는 메서드 구현을 제공한다.
인스턴스 자체가 다형적이면 여러 매개변수 값에 쓸 수 있다. 또 특정 타입에 더 효율적인 구현이 있다면 기본 메서드 대신 그 타입에 맞는 구현을 제공해도 된다.

타입 클래스의 매개변수는 기본적으로 {termAnchor "--tech-term-input-parameters"}[]{deftech (key := "input parameter")}[_입력 매개변수_]이며, {moduleName}`outParam`로 표시하면 {termAnchor "--tech-term-output-parameters"}[]{deftech (key := "output parameter")}[_출력 매개변수_]가 된다.
Lean은 입력 매개변수 자리에 메타변수가 하나도 남지 않아야 인스턴스 탐색을 시작하지만, 출력 매개변수의 값은 탐색 과정에서 정할 수 있다.
클래스의 매개변수는 타입일 수도 있고 일반 값일 수도 있다.
자연수 리터럴을 오버로딩하는 {moduleName}`OfNat`은 오버로딩할 {moduleName}`Nat` 값 자체를 매개변수로 받으므로 인스턴스에서 허용할 수를 제한할 수 있다.

인스턴스에는 {anchorTerm defaultAdd}`@[default_instance]` 속성을 붙일 수 있다.
타입에 메타변수가 있어서 일반적인 탐색으로는 인스턴스를 찾지 못할 때, 이런 기본 인스턴스가 대안으로 선택된다.

# 자주 쓰는 구문과 타입 클래스
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Summary--Type-Classes-for-Common-Syntax"
%%%

Lean의 중위 연산자는 대부분 타입 클래스로 오버로딩한다. 예를 들어 덧셈 연산자에 대응하는 클래스는 {moduleName}`Add`다.
이런 연산자에는 대개 두 인수의 타입이 달라도 되는 이종 연산이 짝을 이룬다.
이종 연산자를 오버로딩하는 클래스는 이름이 {lit}`H`로 시작한다. {moduleName}`HAdd`가 그 예다.

인덱스 표기는 증명을 이용하는 타입 클래스 {moduleName}`GetElem`으로 오버로딩한다.
{moduleName}`GetElem`에는 출력 매개변수가 두 개 있다. 하나는 컬렉션에서 꺼낼 원소의 타입이고, 다른 하나는 인덱스 값이 해당 컬렉션의 범위 안에 있다는 증거가 무엇인지 정하는 함수다.
이 증거를 나타내는 명제를 배열의 원소에 접근할 때 Lean이 증명하려고 한다.
리스트나 배열의 인덱스가 범위 안인지 컴파일 시점에 확인할 수 없다면 인덱스 표기에 {lit}`?`를 붙여 검사를 실행 시점으로 미룰 수 있다.

# 펑터
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Summary--Functors"
%%%


펑터는 매핑 연산을 지원하는 다형적 타입이다.
매핑은 모든 원소를 각자의 자리에서 변환하며 나머지 구조를 바꾸지 않는다.
예를 들어 리스트는 펑터이며, 매핑하면서 원소를 빠뜨리거나 복제하거나 순서를 바꾸어서는 안 된다.

펑터를 정의하는 연산은 {anchorName FunctorDef}`map`이지만 Lean의 {anchorName FunctorDef}`Functor` 타입 클래스에는 주어진 값에 상수 함수를 매핑하는 기본 메서드도 있다. 이 메서드는 다형적 타입 변수에 해당하는 모든 값을 같은 새 값으로 바꾼다.
펑터에 따라서는 전체 구조를 순회하는 것보다 더 효율적으로 이 연산을 수행할 수 있다.

# 인스턴스 자동 생성
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Summary--Deriving-Instances"
%%%


여러 타입 클래스의 구현은 정형화되어 있다.
예를 들어 불리언 동등성 클래스 {moduleName}`BEq`는 보통 두 인수가 같은 생성자로 만들어졌는지 확인한 다음, 그 생성자에 전달된 인수들이 각각 같은지 검사하도록 구현한다.
이런 클래스의 인스턴스는 _자동으로_ 만들 수 있다.

귀납적 타입이나 구조체를 정의할 때 선언 끝에 {kw}`deriving` 절을 붙이면 인스턴스가 자동으로 생긴다.
데이터 타입의 정의 밖에서도 {kw}`deriving instance`{lit}` ... `{kw}`for`{lit}` ...` 명령으로 인스턴스를 생성할 수 있다.
자동 생성을 지원하려면 클래스마다 별도의 처리가 필요하므로 모든 클래스에서 가능한 것은 아니다.

# 강제 변환
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Summary--Coercions"
%%%


강제 변환은 한 타입의 데이터를 다른 타입으로 바꾸는 함수 호출을 삽입해 컴파일 오류가 날 상황을 해결한다.
예를 들어 임의의 타입 {anchorName CoeOption}`α`에서 {anchorTerm CoeOption}`Option α`로 가는 강제 변환 덕분에 {anchorName CoeOption}`some` 생성자 없이 값을 바로 쓸 수 있다. 그래서 {anchorName CoeOption}`Option`을 객체 지향 언어의 널 허용 타입과 비슷한 방식으로 사용할 수 있다.

강제 변환에는 여러 종류가 있고, 각 종류가 해결하는 오류와 이를 나타내는 타입 클래스가 다르다.
{anchorName CoeOption}`Coe` 클래스는 타입 오류를 해결하는 데 쓰인다.
{anchorName Coe}`β` 타입을 기대하는 자리에 {anchorName Coe}`α` 타입의 식이 오면 Lean은 먼저 {anchorName Coe}`α` 값을 {anchorName Coe}`β` 값으로 바꾸는 강제 변환들을 연결하려고 시도하고, 할 수 없을 때만 오류를 표시한다.
{moduleName}`CoeDep`은 변환할 값 자체를 추가 매개변수로 받는다. 따라서 그 값에 대해 다시 인스턴스를 탐색하거나, 인스턴스에서 생성자를 지정해 변환 범위를 제한할 수 있다.
{moduleName}`CoeFun`은 함수 적용을 컴파일할 때 ‘함수가 아니다’라는 오류가 날 상황에 개입한다. 가능하면 함수 자리에 있는 값을 실제 함수로 바꾼다.
