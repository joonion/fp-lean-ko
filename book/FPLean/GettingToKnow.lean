module
public import VersoManual
import FPLean.Examples
import FPLean.GettingToKnow.Evaluating
import FPLean.GettingToKnow.Types
import FPLean.GettingToKnow.FunctionsDefinitions
import FPLean.GettingToKnow.Structures
import FPLean.GettingToKnow.Strings
import FPLean.GettingToKnow.DatatypesPatterns
import FPLean.GettingToKnow.Polymorphism
import FPLean.GettingToKnow.Conveniences
import FPLean.GettingToKnow.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Hello"


#doc (Manual) "Lean과 친해지기" =>
%%%
file := "Getting-to-Know-Lean"
tag := "getting-to-know"
%%%

새 프로그래밍 언어를 소개할 때는 전통적으로 콘솔에 {moduleTerm}`"Hello, world!"`를 출력하는 프로그램을 컴파일하고 실행한다.
이 간단한 프로그램으로 개발 도구를 제대로 설치했는지, 컴파일한 코드를 실행할 수 있는지 확인한다.

하지만 1970년대 이후 프로그래밍 방식도 달라졌다.
오늘날에는 대개 컴파일러가 텍스트 편집기와 연동되어 코드를 작성하는 동안 개발 환경에서 피드백을 받을 수 있다.
Lean도 마찬가지다. Lean은 *언어 서버 프로토콜*(language server protocol)을 확장해 구현했다. 이 프로토콜을 통해 편집기와 통신하면서 사용자가 코드를 입력하는 즉시 피드백을 제공한다.

Python, Haskell, JavaScript처럼 서로 다른 언어에서도 식이나 문장을 입력할 수 있는 *읽기·평가·출력 루프*(read-eval-print-loop, REPL)를 제공한다. 대화형 최상위 환경이나 브라우저 콘솔이라는 이름으로도 접할 수 있다.
사용자가 입력한 내용을 바탕으로 언어 처리기가 결과를 계산해서 보여 준다.
Lean에서는 이런 기능을 편집기 안에서 쓴다. Lean 명령을 입력하면 편집기가 프로그램의 해당 위치에 피드백을 표시한다.
이 장에서는 편집기 안에서 Lean과 상호작용하는 방법을 간략히 살펴본다. {ref "hello-world"}[안녕, 세상아!]에서는 명령줄에서 일괄 처리 모드로 Lean을 실행하는 전통적인 방법을 설명한다.

이 책을 읽을 때는 편집기에 Lean을 열어 두고 예제를 하나씩 직접 입력해 보는 것이 좋다. 예제를 이리저리 바꾸며 어떤 일이 일어나는지 살펴보자!

{include 1 FPLean.GettingToKnow.Evaluating}

{include 1 FPLean.GettingToKnow.Types}

{include 1 FPLean.GettingToKnow.FunctionsDefinitions}

{include 1 FPLean.GettingToKnow.Structures}

{include 1 FPLean.GettingToKnow.DatatypesPatterns}

{include 1 FPLean.GettingToKnow.Polymorphism}

{include 1 FPLean.GettingToKnow.Strings}

{include 1 FPLean.GettingToKnow.Conveniences}

{include 1 FPLean.GettingToKnow.Summary}
