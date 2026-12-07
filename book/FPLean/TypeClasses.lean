module
public import VersoManual
import FPLean.Examples

import FPLean.TypeClasses.Pos
import FPLean.TypeClasses.Polymorphism
import FPLean.TypeClasses.OutParams
import FPLean.TypeClasses.Indexing
import FPLean.TypeClasses.Coercions
import FPLean.TypeClasses.Conveniences
import FPLean.TypeClasses.StandardClasses
import FPLean.TypeClasses.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "오버로딩과 타입 클래스" =>
%%%
file := "Overloading-and-Type-Classes"
tag := "type-classes"
%%%

많은 언어가 내장 데이터 타입을 특별하게 취급한다.
예를 들어 C와 Java에서 {lit}`+`로 {c}`float` 값끼리 또는 {c}`int` 값끼리 더할 수 있지만, 외부 라이브러리의 임의 정밀도 수를 더할 수는 없다.
수 리터럴도 내장 타입에는 그대로 쓸 수 있지만 사용자가 정의한 수 타입에는 쓸 수 없다.
다른 언어에서는 같은 연산자에 새 타입에 맞는 의미를 부여하는 {termAnchor "--tech-term-overloading"}[]{deftech (key := "overloading")}[*오버로딩*](overloading)을 지원한다.
C++와 C# 같은 언어에서는 다양한 내장 연산자를 오버로딩할 수 있고, 컴파일러는 타입 검사기를 이용해 어느 구현을 쓸지 선택한다.

많은 언어에서 수 리터럴과 연산자 외에 함수나 메서드도 오버로딩할 수 있다.
C++, Java, C#, Kotlin에서는 인수의 개수나 타입을 달리해 한 메서드를 여러 가지로 구현할 수 있다.
컴파일러는 인수의 개수와 타입으로 프로그래머가 어느 구현을 호출하려 했는지 판단한다.

함수와 연산자를 이런 식으로 오버로딩하면 중요한 제약이 생긴다. 다형적 함수의 타입 인수를 특정 오버로딩이 정의된 타입들로 한정할 수 없다.
예를 들어 한 메서드를 문자열, 바이트 배열, 파일 포인터에 대해 각각 정의했다고 하자. 이 셋 중 어느 타입이든 받아들이는 두 번째 메서드를 하나로 작성할 방법이 없다.
첫 번째 메서드를 오버로딩한 타입마다 두 번째 메서드도 따로 오버로딩해야 한다. 다형적 정의 하나로 끝날 자리에 비슷비슷한 정의가 여럿 필요해진다.
이 제약 때문에 Java의 동등성 검사처럼 의미가 있는지와 무관하게 가능한 _모든_ 인수 조합에 대해 정의되는 연산자도 있다.
주의하지 않으면 프로그램이 실행 도중 중단되거나 잘못된 결과를 아무 경고 없이 내놓을 수 있다.

Lean은 Haskell에서 처음 선보인 {termAnchor "--tech-term-type-classes"}[]{deftech (key := "type classes")}[*타입 클래스*](type class)를 사용해 오버로딩을 구현한다. 이 방식은 연산자와 함수, 리터럴의 오버로딩을 다형성과 자연스럽게 결합한다.
타입 클래스는 오버로딩할 수 있는 연산들을 한데 묶어 기술한다.
새 타입에 대해 이 연산들을 오버로딩하려면, 그 타입에 맞게 각 연산을 구현해 담은 *인스턴스*(instance)를 만든다.
예를 들어 {anchorName chapterIntro}`Add`라는 타입 클래스는 덧셈이 가능한 타입을 나타낸다. {anchorTerm chapterIntro}`Nat`에 대한 {anchorTerm chapterIntro}`Add` 인스턴스는 {anchorTerm chapterIntro}`Nat`의 덧셈을 구현한다.

객체 지향 언어에 익숙하다면 _클래스_와 _인스턴스_라는 말이 혼동을 일으킬 수 있다. 객체 지향 언어의 클래스 및 인스턴스와 여기서 쓰는 용어는 그리 가까운 개념이 아니다.
다만 말의 뿌리는 같다. 일상에서 ‘클래스’는 공통된 속성을 가진 무리를 가리킨다.
객체 지향 프로그래밍에서 클래스는 실제로 공통 속성을 가진 객체의 무리를 나타내면서 동시에 그 무리를 기술하는 언어의 특정 기능을 가리킨다.
타입 클래스도 공통 속성, 곧 특정 연산의 구현을 갖춘 타입들을 기술하는 수단이다. 그 점을 제외하면 객체 지향 프로그래밍의 클래스와 닮은 점은 거의 없다.

Lean의 타입 클래스에 훨씬 가까운 개념은 Java나 C#의 _인터페이스_다.
둘 다 개념상 관련 있는 연산들을 묶어 기술하며, 하나 또는 여러 타입에 대해 이 연산들을 구현한다.
타입 클래스의 인스턴스도 Java나 C#의 클래스에서 생성한 객체보다는, 그 클래스가 채택한 인터페이스의 요구를 충족하도록 작성한 코드에 가깝다.
다만 Java나 C#의 인터페이스와 달리, 타입을 처음 작성한 사람이 접근할 수 없었던 타입 클래스에도 그 타입의 인스턴스를 만들어 줄 수 있다.
이 점에서는 Rust의 트레이트와 무척 비슷하다.

{include 1 FPLean.TypeClasses.Pos}

{include 1 FPLean.TypeClasses.Polymorphism}

{include 1 FPLean.TypeClasses.OutParams}

{include 1 FPLean.TypeClasses.Indexing}

{include 1 FPLean.TypeClasses.StandardClasses}

{include 1 FPLean.TypeClasses.Coercions}

{include 1 FPLean.TypeClasses.Conveniences}

{include 1 FPLean.TypeClasses.Summary}
