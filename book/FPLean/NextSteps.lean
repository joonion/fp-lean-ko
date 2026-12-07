module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

#doc (Manual) "다음 단계" =>
%%%
tag := "next-steps"
file := "Next-Steps"
htmlSplit := .never
%%%

이 책에서는 Lean으로 함수형 프로그래밍을 하는 데 필요한 기초를 익히고 대화형 정리 증명도 조금 맛보았다. Lean처럼 의존 타입을 지원하는 함수형 언어를 사용하는 방법은 깊이 파고들 만한 주제이고, 더 이야기할 거리도 많다. Lean 4를 더 공부하고 싶다면 관심 분야에 따라 다음 자료를 참고하자.

# Lean 더 배우기
%%%
tag := "learning-lean"
%%%

Lean 4 자체를 더 자세히 알아보려면 다음 자료가 도움이 된다.

 * [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/)는 Lean으로 증명을 작성하는 방법을 안내하는 튜토리얼이다.
 * [The Lean 4 Manual](https://lean-lang.org/doc/reference/latest/)은 Lean 언어와 그 기능을 상세히 설명하는 참고서다.
 * [How To Prove It With Lean](https://djvelleman.github.io/HTPIwL/)은 종이와 연필로 수학 증명을 작성하는 법을 가르치는 정평 있는 교재 [_How To Prove It_](https://www.cambridge.org/highereducation/books/how-to-prove-it/6D2965D625C6836CD4A785A2C843B3DA)와 함께 쓸 수 있는 Lean 보조 교재다.
 * [Metaprogramming in Lean 4](https://github.com/arthurpaulino/lean4-metaprogramming-book)는 중위 연산자와 표기법부터 매크로, 사용자 정의 택틱, Lean 안에 별도 언어를 구현하는 방법까지 Lean을 확장하는 여러 기법을 소개한다.
 * 재귀에 관한 농담을 좋아하는 독자라면 [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/)도 재미있게 읽을 수 있을 것이다.

그래도 Lean을 계속 배우는 가장 좋은 방법은 직접 코드를 읽고 작성하다 막히는 대목에서 문서를 찾아보는 것이다. [Lean Zulip](https://leanprover.zulipchat.com/)은 다른 Lean 사용자를 만나 도움을 청하거나 다른 사람을 도와주기 좋은 곳이다.

# Lean으로 수학 공부하기
%%%
tag := "Functional-Programming-in-Lean--Next-Steps--Mathematics-in-Lean"
%%%

[Lean 커뮤니티 사이트](https://leanprover-community.github.io/learn.html)에는 수학자를 위한 학습 자료가 다양하게 모여 있다.

# 컴퓨터 과학에서 의존 타입 활용하기
%%%
tag := "Functional-Programming-in-Lean--Next-Steps--Using-Dependent-Types-in-Computer-Science"
%%%

Rocq는 Lean과 공통점이 많은 언어다. 컴퓨터 과학을 공부하는 독자에게는 대화형 교재 시리즈 [Software Foundations](https://softwarefoundations.cis.upenn.edu/)가 좋은 출발점이다. 이 시리즈는 컴퓨터 과학에서 Rocq를 어떻게 활용하는지 소개한다. Lean과 Rocq는 바탕이 되는 아이디어가 매우 비슷해서 한쪽에서 익힌 기법을 다른 쪽에도 쉽게 적용할 수 있다.

# 의존 타입으로 프로그래밍하기
%%%
tag := "Functional-Programming-in-Lean--Next-Steps--Programming-with-Dependent-Types"
%%%

인덱스를 갖는 타입족과 의존 타입으로 프로그램을 구성하는 방법을 배우고 싶은 프로그래머에게는 에드윈 브레이디(Edwin Brady)의 [_Type Driven Development with Idris_](https://www.manning.com/books/type-driven-development-with-idris)가 좋은 입문서다. Idris도 Rocq처럼 Lean과 가까운 친척이지만 택틱은 없다.

# 의존 타입 이해하기
%%%
tag := "Functional-Programming-in-Lean--Next-Steps--Understanding-Dependent-Types"
%%%

[_The Little Typer_](https://thelittletyper.com/)는 논리학이나 프로그래밍 언어 이론을 정식으로 공부한 적은 없지만 의존 타입 이론의 핵심 아이디어를 이해하고 싶은 프로그래머를 위한 책이다. 앞에서 소개한 자료들이 최대한 실용적인 접근을 지향한다면, _The Little Typer_는 프로그래밍 개념만을 사용해 의존 타입 이론을 맨 기초부터 하나씩 쌓아 올린다. 한 가지 밝혀 두자면, _Functional Programming in Lean_의 저자는 _The Little Typer_의 공저자이기도 하다.
