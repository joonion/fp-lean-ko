module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.TODO"

#doc (Manual) "감사의 말" =>
%%%
file := "Acknowledgments"
tag := "Functional-Programming-in-Lean--Acknowledgments"
number := false
%%%


Microsoft Research가 집필 비용을 지원하고 누구나 무료로 읽을 수 있도록 해 준 덕분에 이 책을 온라인으로 공개할 수 있었다.
집필하는 동안에도 Microsoft Research의 지원으로 Lean 개발팀에 궁금한 점을 묻고 Lean을 더 쓰기 쉽게 개선하는 데 도움을 받을 수 있었다.
Leonardo de Moura는 이 프로젝트를 제안하고 내가 첫발을 떼도록 도왔다. Chris Lovett은 지속적 통합(CI)과 배포 자동화를 구성했고, 초고를 읽으며 좋은 의견을 들려주었다. Gabriel Ebner는 기술적인 내용을 검토했고, Sarah Smith는 행정 업무가 순조롭게 돌아가도록 챙겨 주었다. Vanessa Rodriguez는 소스 코드 구문 강조 라이브러리를 iOS용 Safari의 특정 버전과 함께 쓸 때 나타나는 까다로운 문제의 원인을 찾도록 도왔다.

이 책을 쓰느라 근무 시간 밖에도 많은 시간을 들였다.
아내 Ellie Thrane Christiansen은 평소보다 더 많은 집안일을 맡아 주었다. 아내가 그렇게 해 주지 않았다면 이 책은 세상에 나올 수 없었을 것이다.
매주 하루씩 더 일하는 나를 지켜보는 가족도 쉽지 않았을 텐데, 집필하는 동안 인내심을 갖고 응원해 주어서 고맙다.

Lean 온라인 커뮤니티는 기술적으로도 정서적으로도 이 프로젝트를 열렬히 지원해 주었다.
특히 오류 메시지의 텍스트를 CI에서 검사하는 동시에 책에도 쉽게 넣을 수 있도록 지원 코드를 작성하려고 Lean의 메타프로그래밍 시스템을 배우던 때에 Sebastian Ullrich가 결정적인 도움을 주었다.
새 개정판을 올리면 몇 시간도 지나지 않아 열성적인 독자들이 실수를 찾아내고 개선점을 제안하면서 따뜻한 격려를 아낌없이 보내 주었다.
특히 문체와 기술적인 내용에 관해 많은 의견을 준 Arien Malec, Asta Halkjær From, Bulhwi Cha, Craig Stuntz, Daniel Fabian, Evgenia Karunus, eyelash, Floris van Doorn, František Silváši, Henrik Böving, Ian Young, Jeremy Salwen, Jireh Loreaux, Kevin Buzzard, Lars Ericson, Liu Yuxi, Mac Malone, Malcolm Langfield, Mario Carneiro, Newell Jensen, Patrick Massot, Paul Chisholm, Pietro Monticone, Tomas Puverle, Yaël Dillies, Zhiyuan Bao, Zyad Hassan에게 감사드린다.
