module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Defs"

#doc (Manual) "모나드 변환기의 순서" =>
%%%
tag := "monad-transformer-order"
file := "Ordering-Monad-Transformers"
%%%

모나드 변환기를 겹쳐 하나의 모나드를 구성할 때는 변환기를 쌓는 순서에 주의해야 한다. 같은 변환기를 쓰더라도 순서가 다르면 다른 모나드가 된다.

다음 {anchorName countLettersClassy}`countLetters`은 앞에서 작성한 함수와 같지만, 구체적인 모나드를 지정하는 대신 타입 클래스로 어떤 효과를 쓸 수 있는지 나타낸다.

```anchor countLettersClassy
def countLetters [Monad m] [MonadState LetterCounts m] [MonadExcept Err m]
    (str : String) : m Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
상태와 예외를 다루는 모나드 변환기는 두 가지 순서로 조합할 수 있다. 어느 순서로 조합하든 두 타입 클래스의 인스턴스를 모두 갖춘 모나드를 얻는다.

```anchor SomeMonads
abbrev M1 := StateT LetterCounts (ExceptT Err Id)
abbrev M2 := ExceptT Err (StateT LetterCounts Id)
```

프로그램이 예외를 던지지 않는 입력으로 실행하면 두 모나드에서 비슷한 결과가 나온다.
```anchor countLettersM1Ok
#eval countLetters (m := M1) "hello" ⟨0, 0⟩
```
```anchorInfo countLettersM1Ok
Except.ok ((), { vowels := 2, consonants := 3 })
```
```anchor countLettersM2Ok
#eval countLetters (m := M2) "hello" ⟨0, 0⟩
```
```anchorInfo countLettersM2Ok
(Except.ok (), { vowels := 2, consonants := 3 })
```
하지만 두 반환값에는 미묘한 차이가 있다. {anchorName M1eval}`M1`에서는 가장 바깥쪽 생성자가 {anchorName MonadExceptT}`Except.ok`이고 그 안에 유닛 생성자와 최종 상태의 쌍이 들어 있다. {anchorName M2eval}`M2`에서는 쌍 자체가 가장 바깥쪽에 있다. 쌍의 첫 원소에서 {anchorName MonadExceptT}`Except.ok`는 유닛 생성자만 감싼다. 최종 상태는 {anchorName MonadExceptT}`Except.ok` 바깥에 있다. 어느 쪽이든 프로그램은 모음과 자음의 개수를 돌려준다.

반면 예외를 일으키는 문자열을 넣으면 두 모나드 중 한쪽에서만 모음과 자음의 개수를 얻는다. {anchorName M1eval}`M1`에서는 예외값만 반환한다.
```anchor countLettersM1Error
#eval countLetters (m := M1) "hello!" ⟨0, 0⟩
```
```anchorInfo countLettersM1Error
Except.error (StEx.Err.notALetter '!')
```
{anchorName SomeMonads}`M2`에서는 예외를 던진 시점의 상태와 예외값이 쌍으로 반환된다.
```anchor countLettersM2Error
#eval countLetters (m := M2) "hello!" ⟨0, 0⟩
```
```anchorInfo countLettersM2Error
(Except.error (StEx.Err.notALetter '!'), { vowels := 2, consonants := 3 })
```

디버깅에 쓸 만한 정보가 더 많으니 {anchorName SomeMonads}`M2`가 {anchorName SomeMonads}`M1`보다 낫다고 생각하기 쉽다. 하지만 같은 프로그램도 {anchorName SomeMonads}`M1`에서 계산한 답과 {anchorName SomeMonads}`M2`에서 계산한 답이 _다를_ 수 있고, 어느 한 답이 반드시 더 낫다고 할 근거는 없다. 프로그램에 예외를 처리하는 단계를 더해 보면 차이가 드러난다.

```anchor countWithFallback
def countWithFallback
    [Monad m] [MonadState LetterCounts m] [MonadExcept Err m]
    (str : String) : m Unit :=
  try
    countLetters str
  catch _ =>
    countLetters "Fallback"
```
이 프로그램은 언제나 성공하지만 성공했을 때의 결과는 다를 수 있다. 예외가 발생하지 않으면 결과는 {anchorName countWithFallback}`countLetters`와 같다.
```anchor countWithFallbackM1Ok
#eval countWithFallback (m := M1) "hello" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM1Ok
Except.ok ((), { vowels := 2, consonants := 3 })
```
```anchor countWithFallbackM2Ok
#eval countWithFallback (m := M2) "hello" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM2Ok
(Except.ok (), { vowels := 2, consonants := 3 })
```
하지만 예외를 던진 뒤 잡으면 최종 상태는 사뭇 달라진다. {anchorName countWithFallbackM1Error}`M1`의 최종 상태에는 {anchorTerm countWithFallback}`"Fallback"`에서 센 글자 수만 남는다.
```anchor countWithFallbackM1Error
#eval countWithFallback (m := M1) "hello!" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM1Error
Except.ok ((), { vowels := 2, consonants := 6 })
```
{anchorName countWithFallbackM2Error}`M2`의 최종 상태에는 명령형 언어에서 기대할 법한 결과가 담긴다. {anchorTerm countWithFallbackM2Error}`"hello!"`에서 센 글자와 {anchorTerm countWithFallback}`"Fallback"`에서 센 글자가 모두 포함된다.
```anchor countWithFallbackM2Error
#eval countWithFallback (m := M2) "hello!" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM2Error
(Except.ok (), { vowels := 4, consonants := 9 })
```

{anchorName countWithFallbackM1Error}`M1`에서는 예외가 발생하면 예외 처리에 들어가기 전의 상태로 ‘되돌아간다’. {anchorName countLettersM2Error}`M2`에서는 예외를 던졌다가 잡아도 그동안 바꾼 상태가 유지된다. {anchorName SomeMonads}`M1`와 {anchorName SomeMonads}`M2`의 정의를 펼쳐 보면 차이가 드러난다. {anchorTerm M1eval}`M1 α`를 펼치면 {anchorTerm M1eval}`LetterCounts → Except Err (α × LetterCounts)`이고 {anchorTerm M2eval}`M2 α`를 펼치면 {anchorTerm M2eval}`LetterCounts → Except Err α × LetterCounts`이다. 즉 {anchorTerm M1eval}`M1 α`는 초기 글자 수를 받아 오류를 반환하거나, {anchorName M1eval}`α` 타입의 결과와 갱신한 글자 수의 쌍을 반환하는 함수다. {anchorName M1eval}`M1`에서 예외를 던지면 최종 상태는 없다. {anchorTerm M2eval}`M2 α`는 초기 글자 수를 받아 {anchorName M2eval}`α` 타입의 결과 또는 오류를 새 글자 수와 쌍으로 반환하는 함수다. {anchorName M2eval}`M2`에서 던진 예외에는 상태가 함께 따라온다.

# 순서를 바꿀 수 있는 모나드
%%%
tag := "commuting-monads"
%%%

함수형 프로그래밍에서는 두 모나드 변환기의 순서를 바꾸어도 프로그램의 의미가 달라지지 않을 때 두 변환기가 _서로 교환 가능하다_(commute)고 한다. {anchorName SomeMonads}`StateT`와 {anchorName SomeMonads}`ExceptT`의 순서를 바꾸면 프로그램의 결과가 달라질 수 있으므로 상태와 예외는 서로 교환할 수 없다. 일반적으로 모나드 변환기의 순서를 마음대로 바꿀 수 있다고 기대해서는 안 된다.

물론 서로 교환 가능한 변환기도 있다. 예를 들어 {anchorName SomeMonads}`StateT`를 두 번 썼다면 둘의 순서를 바꿔도 된다. {anchorTerm StateTDoubleA}`StateT σ (StateT σ' Id) α`의 정의를 펼치면 타입은 {anchorTerm StateTDoubleA}`σ → σ' → ((α × σ) × σ')`가 되고 {anchorTerm StateTDoubleB}`StateT σ' (StateT σ Id) α`를 펼치면 {anchorTerm StateTDoubleB}`σ' → σ → ((α × σ') × σ)`가 된다. 차이는 반환 타입 안에서 {anchorName StateTDoubleA}`σ`와 {anchorName StateTDoubleA}`σ'`가 중첩되는 위치와 인수를 받는 순서뿐이다. 어느 쪽이든 호출하는 코드는 같은 입력을 제공하고 같은 출력을 받는다.

변경 가능한 상태와 예외를 모두 지원하는 언어는 대부분 {anchorName SomeMonads}`M2`처럼 동작한다. 그런 언어에서는 예외가 발생할 때 _되돌려야 하는_ 상태를 표현하기가 어렵다. 그래서 대개 {anchorName SomeMonads}`M1`에서 상태값을 명시적으로 넘기는 것과 비슷한 방식으로 이 동작을 흉내 내야 한다. 모나드 변환기를 쓰면 문제에 맞게 효과의 순서와 의미를 정할 자유가 있으며, 어느 쪽이든 프로그램을 작성하기는 마찬가지로 쉽다. 그만큼 순서를 고를 때 주의도 필요하다. 표현력이 크면 표현한 내용이 의도와 맞는지 확인할 책임도 따른다. 그런 점에서 {anchorName countWithFallback}`countWithFallback`의 타입 시그니처는 아마 필요 이상으로 일반적일 것이다.


# 연습문제
%%%
tag := "monad-transformer-order-exercises"
%%%

 * {anchorName m}`ReaderT`와 {anchorName SomeMonads}`StateT`의 정의를 펼치고 결과 타입의 의미를 따져 두 변환기가 서로 교환 가능함을 확인하라.
 * {anchorName m}`ReaderT`와 {anchorName SomeMonads}`ExceptT`는 서로 교환 가능한가? 정의를 펼치고 결과 타입을 분석해 답을 확인하라.
 * {anchorName Many (module:=Examples.Monads.Many)}`Many`의 정의를 바탕으로 모나드 변환기 {lit}`ManyT`를 만들고 알맞은 {anchorName AlternativeOptionT}`Alternative` 인스턴스를 제공하라. {anchorName AlternativeOptionT}`Monad` 법칙을 만족하는지 확인하라.
 * {lit}`ManyT`와 {anchorName SomeMonads}`StateT`는 서로 교환 가능한가? 가능하다면 정의를 펼치고 결과 타입을 분석해 답을 확인하라. 불가능하다면 {lit}`ManyT (StateT σ Id)`에서 프로그램 하나를, {lit}`StateT σ (ManyT Id)`에서 프로그램 하나를 작성하라. 각 프로그램에서 해당 변환기 순서를 쓰는 편이 더 자연스러워야 한다.
