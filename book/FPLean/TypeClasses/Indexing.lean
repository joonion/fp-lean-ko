module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "배열과 인덱스" =>
%%%
file := "Arrays-and-Indexing"
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Arrays-and-Indexing"
%%%


앞의 {ref "props-proofs-indexing"}[막간]에서는 인덱스 표기로 리스트에서 특정 위치의 원소를 찾는 방법을 살펴보았다.
이 표기 역시 타입 클래스가 담당하므로 여러 타입에 쓸 수 있다.

# 배열
%%%
tag := "array-indexing"
%%%

예를 들어 Lean의 *배열*(array)은 대다수 용도에서 연결 리스트보다 훨씬 효율적이다.
{anchorTerm arrVsList}`Array α`는 {anchorName arrVsList}`α` 타입의 값을 담고 크기가 동적으로 변하는 배열이다. Java의 {java}`ArrayList`, C++의 {cpp}`std::vector`, Rust의 {rust}`Vec`와 비슷하다.
{anchorTerm arrVsList}`List`에서는 {anchorName arrVsList}`cons` 생성자 하나를 지날 때마다 포인터를 따라가지만 배열은 메모리의 연속된 구간을 차지하므로 프로세서 캐시를 훨씬 잘 활용한다.
배열에서 인덱스로 값을 찾는 데는 *상수 시간*(constant time)이 걸리지만 연결 리스트에서는 인덱스에 비례하는 시간이 걸린다.

Lean 같은 순수 함수형 언어에서는 자료구조의 특정 위치에 저장한 값을 직접 바꿀 수 없다.
원하는 변경을 반영한 복사본을 만드는 방식이다.
다만 실제로 항상 복사하는 것은 아니다. 배열을 가리키는 참조가 딱 하나면 Lean 컴파일러와 런타임이 내부적으로 기존 배열의 값을 직접 바꾸는 최적화를 적용할 수 있다.

배열은 리스트처럼 쓰되 맨 앞에 {lit}`#`을 붙인다.

```anchor northernTrees
def northernTrees : Array String :=
  #["sloe", "birch", "elm", "oak"]
```
배열의 원소 개수는 {anchorName arrVsList}`Array.size`로 구한다. 예를 들어 {anchorTerm northernTreesSize}`northernTrees.size`를 평가한 값은 {anchorTerm northernTreesSize}`4`다.
리스트처럼 배열의 크기보다 작은 인덱스를 표기에 넣으면 해당 위치의 값을 찾을 수 있다.
예를 들어 {anchorTerm northernTreesTwo}`northernTrees[2]`의 값은 {anchorTerm northernTreesTwo}`"elm"`이다.
또한 컴파일러는 리스트에서처럼 인덱스가 범위 안이라는 증명을 요구한다. 범위 밖의 원소를 찾으려 하면 컴파일 오류가 난다.
예를 들어 {anchorTerm northernTreesEight}`northernTrees[8]`을 입력하면 다음 메시지가 나온다.
```anchorError northernTreesEight
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ 8 < northernTrees.size
```

# 비어 있지 않은 리스트
%%%
tag := "non-empty-list-indexing"
%%%

*비어 있지 않은 리스트*(non-empty list)는 머리와 꼬리를 필드로 가진 구조체로 정의할 수 있다. 머리 필드에 첫 원소를 담고 꼬리 필드에 나머지 원소들을 담는다. 꼬리는 비어 있을 수도 있는 일반 리스트다.

```anchor NonEmptyList
structure NonEmptyList (α : Type) : Type where
  head : α
  tail : List α
```
예를 들어 {moduleName}`idahoSpiders`는 미국 아이다호주에 서식하는 거미 몇 종을 담은 비어 있지 않은 리스트다. {anchorTerm firstSpider}`"Banded Garden Spider"`를 시작으로 네 종이 더 있어 모두 다섯 종이다.

```anchor idahoSpiders
def idahoSpiders : NonEmptyList String := {
  head := "Banded Garden Spider",
  tail := [
    "Long-legged Sac Spider",
    "Wolf Spider",
    "Hobo Spider",
    "Cat-faced Spider"
  ]
}
```

재귀 함수로 이 리스트의 특정 인덱스에 있는 값을 찾으려면 세 가지 경우를 고려해야 한다.
 1. 인덱스가 {anchorTerm NEListGetHuh}`0`이면 머리를 반환한다.
 2. 인덱스가 {anchorTerm NEListGetHuh}`n + 1`이고 꼬리가 비어 있으면 인덱스가 범위 밖이다.
 3. 인덱스가 {anchorTerm NEListGetHuh}`n + 1`이고 꼬리가 비어 있지 않으면 꼬리와 {anchorTerm NEListGetHuh}`n`을 인수로 함수를 재귀 호출할 수 있다.

예를 들어 {moduleName}`Option`을 반환하는 조회 함수는 다음처럼 쓴다.

```anchor NEListGetHuh
def NonEmptyList.get? : NonEmptyList α → Nat → Option α
  | xs, 0 => some xs.head
  | {head := _, tail := []}, _ + 1 => none
  | {head := _, tail := h :: t}, n + 1 => get? {head := h, tail := t} n
```
패턴 매칭의 각 분기가 위의 세 경우에 하나씩 대응한다.
정의의 본문은 암시적으로 그 정의의 이름 공간에 속하므로 {anchorName NEListGetHuh}`get?`를 재귀 호출할 때 {moduleName}`NonEmptyList`이라는 접두어를 붙이지 않아도 된다.
인덱스가 0보다 크면 일반 리스트의 조회 연산 {anchorTerm NEListGetHuhList}`xs.tail[n]?`를 쓰는 방법도 있다.

```anchor NEListGetHuhList
def NonEmptyList.get? : NonEmptyList α → Nat → Option α
  | xs, 0 => some xs.head
  | xs, n + 1 => xs.tail[n]?
```

리스트에 원소가 하나면 유효한 인덱스는 {anchorTerm nats}`0`뿐이다.
원소가 두 개면 {anchorTerm nats}`0`과 {anchorTerm nats}`1`이 유효하고, 원소가 세 개면 {anchorTerm nats}`0`, {anchorTerm nats}`1`, {anchorTerm nats}`2`가 유효하다.
즉 비어 있지 않은 리스트에서 유효한 인덱스는 리스트 전체의 길이보다 작은 자연수다. 이는 꼬리의 길이보다 작거나 같은 자연수와 같다.

인덱스가 범위 안에 있다는 조건은 {kw}`abbrev`로 정의하는 편이 좋다. 인덱스가 유효하다는 증거를 찾는 택틱은 수의 부등식은 풀 수 있지만 {moduleName}`NonEmptyList.inBounds`이라는 이름 자체에 대해서는 아무것도 모르기 때문이다.

```anchor inBoundsNEList
abbrev NonEmptyList.inBounds (xs : NonEmptyList α) (i : Nat) : Prop :=
  i ≤ xs.tail.length
```
이 함수는 참일 수도 거짓일 수도 있는 명제를 반환한다.
예를 들어 {moduleName}`idahoSpiders`에서 {anchorTerm spiderBoundsChecks}`2`는 범위 안에 있지만 {anchorTerm spiderBoundsChecks}`5`는 범위 밖에 있다.

```anchor spiderBoundsChecks
theorem atLeastThreeSpiders : idahoSpiders.inBounds 2 := by decide

theorem notSixSpiders : ¬idahoSpiders.inBounds 5 := by decide
```
논리 부정 연산자는 우선순위가 매우 낮다. 따라서 {anchorTerm spiderBoundsChecks}`¬idahoSpiders.inBounds 5`는 {anchorTerm spiderBoundsChecks'}`¬(idahoSpiders.inBounds 5)`와 같다.


이제 인덱스가 유효하다는 증거를 인수로 받는 조회 함수를 작성할 수 있다. 유효한 원소를 찾는다는 보장이 있으므로 {moduleName}`Option`을 반환할 필요가 없다. 컴파일 시점에 증거를 확인하는 일반 리스트의 조회 연산에 처리를 맡기면 된다.

```anchor NEListGet
def NonEmptyList.get (xs : NonEmptyList α)
    (i : Nat) (ok : xs.inBounds i) : α :=
  match i with
  | 0 => xs.head
  | n + 1 => xs.tail[n]
```
물론 같은 증거를 받아들이는 표준 라이브러리 함수에 맡기지 않고 이 함수에서 직접 증거를 사용할 수도 있다.
그러려면 뒤에서 배울 명제와 증명을 다루는 기법이 필요하다.


# 인덱스 표기 오버로딩
%%%
tag := "overloading-indexing"
%%%

컬렉션 타입에 {anchorName GetElem}`GetElem` 타입 클래스의 인스턴스를 정의하면 인덱스 표기를 오버로딩할 수 있다.
다양한 용도에 쓸 수 있도록 {anchorName GetElem}`GetElem`은 매개변수를 네 개 받는다.
 * 컬렉션의 타입
 * 인덱스의 타입
 * 컬렉션에서 꺼내는 원소의 타입
 * 인덱스가 범위 안에 있다는 증거로 무엇이 필요한지 정하는 함수

원소 타입과 증거의 조건을 정하는 함수는 모두 출력 매개변수다.
{anchorName GetElem}`GetElem`에는 메서드가 {anchorName GetElem}`getElem` 하나뿐이다. 컬렉션 값, 인덱스 값, 그리고 인덱스가 유효하다는 증거를 인수로 받아 원소 하나를 반환한다.

```anchor GetElem
class GetElem
    (coll : Type)
    (idx : Type)
    (item : outParam Type)
    (inBounds : outParam (coll → idx → Prop)) where
  getElem : (c : coll) → (i : idx) → inBounds c i → item
```

{anchorTerm GetElemNEList}`NonEmptyList α`의 경우 매개변수는 다음과 같다.
 * 컬렉션의 타입은 {anchorTerm GetElemNEList}`NonEmptyList α`다.
 * 인덱스의 타입은 {anchorName GetElemNEList}`Nat`이다.
 * 원소의 타입은 {anchorName GetElemNEList}`α`다.
 * 인덱스가 꼬리의 길이보다 작거나 같으면 범위 안이다.

실제로 {anchorTerm GetElemNEList}`GetElem` 인스턴스의 구현은 {anchorTerm GetElemNEList}`NonEmptyList.get`에 바로 맡길 수 있다.

```anchor GetElemNEList
instance : GetElem (NonEmptyList α) Nat α NonEmptyList.inBounds where
  getElem := NonEmptyList.get
```
이 인스턴스를 정의하면 {anchorTerm GetElemNEList}`NonEmptyList`도 {moduleName}`List`만큼 간편하게 쓸 수 있다.
{anchorTerm firstSpider}`idahoSpiders.head`를 평가하면 {anchorTerm firstSpider}`"Banded Garden Spider"`가 나오고, {anchorTerm tenthSpider}`idahoSpiders[9]`를 입력하면 다음과 같은 컴파일 오류가 난다.
```anchorError tenthSpider
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ idahoSpiders.inBounds 9
```

컬렉션 타입과 인덱스 타입 모두 {anchorTerm ListPosElem}`GetElem` 타입 클래스의 입력 매개변수이므로 기존 컬렉션을 조회할 때 새 타입을 인덱스로 쓸 수도 있다.
양수를 나타내는 {anchorTerm ListPosElem}`Pos`도 {anchorTerm ListPosElem}`List`의 인덱스로 충분히 쓸 만하다. 다만 첫 번째 원소를 가리킬 수 없다는 점에 유의하자.
다음 {anchorTerm ListPosElem}`GetElem` 인스턴스 덕분에 리스트 원소를 찾을 때 {anchorTerm ListPosElem}`Pos`를 {moduleName}`Nat`만큼 편하게 쓸 수 있다.

```anchor ListPosElem
instance : GetElem (List α) Pos α
    (fun list n => list.length > n.toNat) where
  getElem (xs : List α) (i : Pos) ok := xs[i.toNat]
```

인덱스가 꼭 수여야 하는 것도 아니다.
예를 들어 {moduleName}`Bool`을 점의 필드를 선택하는 데 쓸 수 있다. {moduleName}`false`는 {anchorTerm PPointBoolGetElem}`x`에, {moduleName}`true`는 {anchorTerm PPointBoolGetElem}`y`에 대응시켜 보자.

```anchor PPointBoolGetElem
instance : GetElem (PPoint α) Bool α (fun _ _ => True) where
  getElem (p : PPoint α) (i : Bool) _ :=
    if not i then p.x else p.y
```
이 경우 두 불리언 값이 모두 유효한 인덱스다.
가능한 모든 {moduleName}`Bool` 값이 범위 안에 있으므로 증명할 명제는 언제나 참인 {moduleName}`True`이면 된다.
