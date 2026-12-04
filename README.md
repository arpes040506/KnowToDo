# KnowToDo V3 Cloud 공식 웹사이트 (별도 배포용)

이 폴더는 KnowToDo 앱과 **완전히 분리된** 공식 웹사이트(`https://arpes040506.github.io/KnowToDo/`) Git 저장소입니다.
기존 `arpes040506/KnowToDo` 저장소의 최신 커밋 위에 V3 웹사이트 변경사항이 이미 커밋되어 있습니다.

## 1) KnowToDo V3 공식 웹사이트 바로 반영 (`git push`)

```bash
cd knowtodo-website
git push origin main
```

## 2) Google AdSense 루트 사이트(`arpes040506.github.io`) 반영 (`git push`)

Google AdSense는 서브 경로(`/KnowToDo`)가 아니라 도메인 루트(`https://arpes040506.github.io/`)의 코드 스니펫과 `ads.txt`를 확인합니다.
현재 `https://arpes040506.github.io/`는 404 상태이므로, GitHub에서 본인 계정 아래 **`arpes040506.github.io`** 이름의 Public 저장소를 하나 만든 뒤 아래 명령어로 push 하세요.

```bash
cd root-github-pages
git push -u origin main
```
