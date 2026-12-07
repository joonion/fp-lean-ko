module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean
example_module Examples.Strings

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Strings"

#doc (Manual) "문자, 문자열, 슬라이스" =>
%%%
file := "Characters___-Strings___-and-Slices"
tag := "chars-strings-slices"
%%%

Lean에서 문자열은 유니코드 텍스트를 담는다.
구체적으로 문자열은 *문자*(character)를 순서대로 나열한 것이며, 각 문자는 유니코드 코드 포인트 하나에 해당한다.
문자열은 큰따옴표 안에, 개별 문자는 작은따옴표 안에 적는다.
문자열의 타입은 {anchorName names}`String`이고 문자의 타입은 {anchorName names}`Char`이다.

:::paragraph
문자열은 {anchorTerm helloWorld}`++` 연산자로 이어 붙일 수 있다.
```anchor helloWorld
#eval "Hello, " ++ "world"
```
```anchorInfo helloWorld
"Hello, world"
```

문자열 끝에 문자 하나를 붙이려면 {anchorName pushExplicit}`String.push`를 쓴다.
```anchor pushExplicit
#eval String.push "Hello" '!'
```
```anchorInfo pushExplicit
"Hello!"
```

구조체의 접근 함수에 쓰던 {ref "behind-the-scenes"}[점 표기법]으로도 이 함수를 호출할 수 있다.
```anchor push
#eval "Hello".push '!'
```
```anchorInfo push
"Hello!"
```
:::


# 슬라이스
%%%
tag := "string-slices"
%%%

Lean은 문자열을 UTF-8로 인코딩한 바이트 배열과 미리 세어 둔 문자 개수로 표현한다.
따라서 문자열에서 문자 하나만 지워도 나머지 문자를 새 문자열에 복사해야 할 수 있다.

문자열 처리 코드를 작은 연산의 조합으로 작성할 수 있도록, 많은 문자열 연산이 기존 문자열의 한 구간인 {termAnchor "--tech-term-string-slices"}[]{deftech (key := "string slice")}[*문자열 슬라이스*](string slice)를 반환한다.
문자열 슬라이스의 타입은 {anchorName names}`String.Slice`다.
슬라이스는 문자열에 대한 참조와 구간의 시작 및 끝 위치를 담는다. 여러 슬라이스가 같은 문자열을 공유할 수 있다.
문자열의 앞부분을 잘라 내는 등의 연산은 새 문자열을 할당하지 않고 슬라이스를 반환한다. 문자열 API의 상당 부분은 슬라이스에도 구현되어 있다.

슬라이스를 반환하는 연산 중 {anchorName names}`String.trimAscii`는 문자열 양 끝에서 공백, 탭, 줄바꿈, 캐리지 리턴 문자를 제거한 구간을 반환한다.
{anchorName names}`String.drop`과 {anchorName names}`String.dropEnd`는 각각 문자열의 앞이나 뒤에서 지정한 개수만큼 문자를 제거하고, {anchorName names}`String.dropWhile`과 {anchorName names}`String.dropEndWhile`는 각각 문자열의 앞이나 뒤에서 패턴과 일치하는 동안 문자를 모두 제거한다.
여기서 문자열 검색에 쓰는 패턴은 {ref "pattern-matching"}[패턴 매칭]에 쓰는 패턴과 다르다. 문자열 API에서 패턴은 찾으려는 문자나 부분 문자열을 지정하는 함수 인수다.
슬라이스를 만드는 문자열 함수는 슬라이스 API에서도 모두 쓸 수 있다. 따라서 문자열 연산을 여러 단계로 나누어 작성해도 중간 결과를 문자열로 복사할 필요가 없다.

:::paragraph
다음 코드는 중간 문자열을 할당하지 않고 문자열의 앞뒤에서 문자를 제거한다.
```anchor copy
#eval (("small tortoiseshell".drop 6).dropEnd 5).copy
```
```anchorInfo copy
"tortoise"
```
{anchorName names}`String.Slice.copy`는 원래 문자열에서 슬라이스가 가리키는 구간을 복사해 반환한다.
처음에 {anchorName names}`String.drop`을 호출하면 슬라이스가 나오고, 이어서 {anchorName names}`String.Slice.dropEnd`를 호출하면 범위를 조정한 슬라이스가 나온다.
마지막으로 {anchorName copy}`copy`를 호출할 때 다시 문자열을 만든다.
:::

문자열과 달리 슬라이스는 문자 개수를 미리 저장해 두지 않는다.
UTF-8로 인코딩한 문자 하나가 여러 바이트를 차지할 수 있으므로 문자열 슬라이스의 길이를 효율적으로 구할 방법은 없다.
다만 슬라이스가 비었는지는 {anchorName names}`String.Slice.isEmpty`로 확인할 수 있다.

# 문자열에서 패턴 찾기
%%%
tag := "string-matching"
%%%


{anchorName names}`String.dropWhile`이나 {anchorName names}`String.dropEndWhile`처럼 문자열의 일부가 패턴과 일치하는지 검사하는 함수는 오버로딩되어 있다.
따라서 여러 종류의 _패턴_으로 호출할 수 있으며, 어떤 부분 문자열이 일치하는지는 패턴의 종류에 따라 달라진다.

:::paragraph
패턴이 문자 하나이면 그 문자가 연달아 나오는 구간을 제거한다.
```anchor dropEndWhileChar
#eval "red admiral".dropEndWhile 'l'
```
```anchorInfo dropEndWhileChar
red admira
```
출력에 따옴표가 없는 까닭은 결과가 문자열 슬라이스이기 때문이다. 슬라이스는 양쪽에 따옴표를 붙이지 않고 표시한다.
패턴으로 문자열을 쓸 수도 있다. 이때는 해당 문자열 전체가 연달아 나오는 구간을 제거한다.
```anchor dropWhileString
#eval "the the butterfly".dropWhile "the "
```
```anchorInfo dropWhileString
butterfly
```
일부만 일치하면 제거하지 않는다.
```anchor dropWhileString2
#eval ("a gray grayling".drop 2).dropWhile "gray "
```
```anchorInfo dropWhileString2
grayling
```
{anchorName names}`true`나 {anchorName names}`false`를 반환하는 함수도 패턴이 될 수 있다.
함수가 {anchorName names}`false`를 반환할 때까지 문자를 제거한다.
다음 예에서는 끝의 공백이 남아 있음을 보여 주려고 슬라이스를 문자열로 변환했다.
```anchor dropEndWhileFun
#eval ("red admiral".dropEndWhile Char.isAlpha).copy
```
```anchorInfo dropEndWhileFun
"red "
```
:::


# 마주칠 수 있는 메시지
%%%
tag := "string-messages-you-may-meet"
%%%

문자열에서 패턴을 찾는 함수의 오버로딩에는 이 책 뒤에서 배울 {ref "type-classes"}[타입 클래스]와 {ref "dependent-types"}[의존 타입]을 쓴다.
이 기능들을 배우기 전이라도 다음 두 오류 메시지는 읽는 법을 알아 두면 좋다.

:::paragraph
패턴을 전달하지 않고 함수를 호출하면 오류가 난다.
```anchor dropEndWhileNoArg
#eval "red admiral".dropEndWhile
```
```anchorError dropEndWhileNoArg
don't know how to synthesize implicit argument `ρ`
  @String.dropEndWhile ?m.2 "red admiral"
context:
⊢ Type
```
패턴을 주지 않아 Lean이 어떤 패턴 타입을 쓸지 결정할 수 없다는 뜻이다. 패턴을 전달하면 해결된다.
:::


:::paragraph
유효한 패턴이 될 수 없는 인수로 호출하면 컴파일 오류가 난다.
```anchor dropEndWhileListArg
#eval "12345abcde".dropEndWhile [12]
```
```anchorError dropEndWhileListArg
failed to synthesize instance of type class
  String.Slice.Pattern.BackwardPattern [12]

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
{anchorTerm dropEndWhileListArg}`[12]` 패턴에 대해서는 {anchorName names}`String.dropEndWhile`의 오버로딩이 정의되어 있지 않다는 뜻이다.
함수, 문자, 문자열처럼 유효한 패턴을 전달하면 해결된다.
:::
