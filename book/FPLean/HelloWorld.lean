module
public import VersoManual
import FPLean.Examples

import FPLean.HelloWorld.RunningAProgram
import FPLean.HelloWorld.StepByStep
import FPLean.HelloWorld.StartingAProject
import FPLean.HelloWorld.Cat
import FPLean.HelloWorld.Conveniences
import FPLean.HelloWorld.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean


#doc (Manual) "안녕, 세상아!" =>
%%%
file := "Hello___-World___"
tag := "hello-world"
%%%

Lean은 프로그래머가 즐겨 쓰는 텍스트 편집기 안에서 다양한 피드백을 받도록 풍부한 대화형 환경을 제공한다. 동시에 실제로 실행할 프로그램을 작성하는 언어이기도 하다.
그래서 Lean에는 일괄 처리 모드로 실행하는 컴파일러와 빌드 시스템, 패키지 관리자 등 프로그램 개발에 필요한 도구가 갖추어져 있다.

{ref "getting-to-know"}[앞 장]에서는 Lean 함수형 프로그래밍의 기초를 배웠다. 이 장에서는 프로젝트를 시작하고 프로그램을 컴파일한 뒤 그 결과를 실행하는 방법을 살펴본다.
표준 입력에서 데이터를 읽거나 파일을 생성하는 식으로 주변 환경과 상호작용하는 프로그램을 보면, 계산이란 수학식의 평가라는 관점과 어떻게 조화를 이루는지 곧바로 이해하기는 어렵다.
이 장에서는 Lean의 빌드 도구를 알아보고, 외부 세계와 상호작용하는 함수형 프로그램을 어떻게 이해하면 좋을지도 살펴본다.

{include 1 FPLean.HelloWorld.RunningAProgram}

{include 1 FPLean.HelloWorld.StepByStep}

{include 1 FPLean.HelloWorld.StartingAProject}

{include 1 FPLean.HelloWorld.Cat}

{include 1 FPLean.HelloWorld.Conveniences}

{include 1 FPLean.HelloWorld.Summary}
