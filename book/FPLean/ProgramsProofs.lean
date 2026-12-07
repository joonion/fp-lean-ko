module
public import VersoManual
import FPLean.Examples

import FPLean.ProgramsProofs.TailRecursion
import FPLean.ProgramsProofs.TailRecursionProofs
import FPLean.ProgramsProofs.ArraysTermination
import FPLean.ProgramsProofs.Inequalities
import FPLean.ProgramsProofs.Fin
import FPLean.ProgramsProofs.InsertionSort
import FPLean.ProgramsProofs.SpecialTypes
import FPLean.ProgramsProofs.Summary


open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.TODO"

#doc (Manual) "프로그래밍, 증명, 성능" =>
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance"
file := "Programming___-Proving___-and-Performance"
%%%

이 장에서는 프로그래밍을 다룬다. 프로그램은 올바른 결과를 계산해야 하고, 그 과정도 효율적이어야 한다. 효율적인 함수형 프로그램을 작성하려면 자료구조를 적절히 사용하는 방법과 프로그램을 실행하는 데 드는 시간과 공간을 따져 보는 방법을 모두 알아야 한다.

이 장에서는 증명도 다룬다. Lean에서 효율적인 프로그램을 작성하는 데 특히 중요한 자료구조가 배열이다. 배열을 안전하게 사용하려면 인덱스가 범위 안에 있다는 증명이 필요하다. 게다가 배열을 다루는 알고리즘 가운데 쓸모 있는 것들은 대부분 구조적 재귀를 따르지 않고 배열을 순회한다. 이런 알고리즘이 실제로 종료하더라도 Lean이 언제나 자동으로 이를 확인할 수 있는 것은 아니다. 이때 프로그램이 왜 종료하는지 증명할 수 있다.

프로그램을 더 빠르게 고치다 보면 코드를 이해하기 어려워질 때가 많다. 두 프로그램이 서로 다른 알고리즘이나 구현 기법을 사용하더라도, 항상 같은 결과를 계산한다는 사실 역시 증명할 수 있다. 그러면 느리지만 이해하기 쉬운 프로그램을 빠르고 복잡한 프로그램의 명세로 삼을 수 있다.

증명과 프로그래밍을 결합하면 안전하면서도 효율적인 프로그램을 작성할 수 있다. 증명이 있으면 실행 중에 범위를 검사하는 과정을 생략할 수 있고, 많은 테스트가 필요 없어진다. 실행 성능을 희생하지 않고도 프로그램이 올바르게 작동한다는 확신을 얻을 수 있다. 다만 프로그램에 관한 정리를 증명하는 데는 시간과 비용이 많이 들 수 있으므로 다른 도구를 쓰는 편이 더 경제적일 때도 많다.

대화형 정리 증명은 깊이 있는 주제다. 이 장에서는 Lean으로 프로그래밍할 때 실제로 마주치는 증명을 중심으로 그 일부만 맛본다. 흥미로운 정리 가운데는 프로그래밍과 직접 관련이 없는 것이 훨씬 많다. 더 공부할 자료는 {ref "next-steps"}[다음 단계]에 소개했다. 하지만 프로그래밍을 배울 때와 마찬가지로 증명도 직접 작성해 보는 것만큼 좋은 공부는 없다. 이제 시작해 보자!

{include 1 FPLean.ProgramsProofs.TailRecursion}

{include 1 FPLean.ProgramsProofs.TailRecursionProofs}

{include 1 FPLean.ProgramsProofs.ArraysTermination}

{include 1 FPLean.ProgramsProofs.Inequalities}

{include 1 FPLean.ProgramsProofs.Fin}

{include 1 FPLean.ProgramsProofs.InsertionSort}

{include 1 FPLean.ProgramsProofs.SpecialTypes}

{include 1 FPLean.ProgramsProofs.Summary}
