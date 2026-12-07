module
public import VersoManual

import FPLean.Examples

import FPLean.MonadTransformers.ReaderIO
import FPLean.MonadTransformers.Transformers
import FPLean.MonadTransformers.Order
import FPLean.MonadTransformers.Do
import FPLean.MonadTransformers.Conveniences
import FPLean.MonadTransformers.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads"

#doc (Manual) "모나드 변환기" =>
%%%
file := "Monad-Transformers"
tag := "Functional-Programming-in-Lean--Monad-Transformers"
%%%

모나드는 순수 언어에서 여러 부수 효과를 표현하는 방법이다. 모나드마다 제공하는 효과가 다르다. 상태를 다루는 모나드도 있고 오류를 처리하는 모나드도 있다. 비결정적 탐색, 리더, 심지어 연속처럼 대부분의 언어에서는 쓸 수 없는 유용한 효과도 여러 모나드로 표현할 수 있다.

응용 프로그램은 흔히 모나드 없이 작성한, 테스트하기 쉬운 핵심 함수들과 이를 감싸는 바깥 코드로 이루어진다. 바깥 코드에서는 모나드로 응용 프로그램에 필요한 동작을 표현한다. 이런 모나드는 이미 익숙한 요소를 조합해 만든다.
 * 변경 가능한 상태는 타입이 같은 함수 매개변수와 반환값으로 표현한다.
 * 오류 처리는 {moduleName}`Except`처럼 성공과 실패를 나타내는 생성자가 있는 반환 타입으로 표현한다.
 * 로그 기록은 반환값과 로그를 쌍으로 묶어 표현한다.

그런데 모나드를 하나하나 직접 작성하려면 여러 타입 클래스의 정의를 비슷한 형태로 되풀이해야 해서 번거롭다. 각 구성 요소를 떼어 내 다른 모나드에 효과를 하나 더하는 방식으로 정의할 수도 있다. 이러한 정의를 *모나드 변환기*(monad transformer)라고 한다. 여러 모나드 변환기를 조합해 구체적인 모나드를 만들면 훨씬 많은 코드를 재사용할 수 있다.

{include 1 FPLean.MonadTransformers.ReaderIO}

{include 1 FPLean.MonadTransformers.Transformers}

{include 1 FPLean.MonadTransformers.Order}

{include 1 FPLean.MonadTransformers.Do}

{include 1 FPLean.MonadTransformers.Conveniences}

{include 1 FPLean.MonadTransformers.Summary}
