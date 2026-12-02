/* =====================================================================
   메인 화면 스크립트 (현호작성)
   1. 맞춤형 강의검색 : 학교급을 고르면 학년 목록을 바꾼다
   2. 과목 바로가기 넘기기   3. 맞춤형 강의 탭   4. 강의 카드 넘기기
   5. 강의 목록 검색 조건 태그
   ===================================================================== */
document.addEventListener("DOMContentLoaded", function () {

	/* ---------- 1. 학교급 -> 학년 목록 ---------- */
	var levelSelect = document.querySelector(".js-cs-level");
	var gradeSelect = document.querySelector(".js-cs-grade");

	if (levelSelect && gradeSelect) {
		levelSelect.addEventListener("change", function () {
			var option = levelSelect.options[levelSelect.selectedIndex];
			var maxGrade = parseInt(option.getAttribute("data-max-grade"), 10) || 0;

			// 학년 목록 새로 만들기 (초등학교 1~6, 중·고등학교 1~3)
			gradeSelect.length = 1;   // "학년 선택" 만 남긴다
			for (var g = 1; g <= maxGrade; g++) {
				gradeSelect.add(new Option(g + "학년", String(g)));
			}
			// 강의 목록 검색창이면 학년 뒤에 "초등 공통" 같은 학년 없는 강의 선택 (값 0)
			var commonLabel = option.getAttribute("data-common-label");
			if (commonLabel && maxGrade > 0) {
				gradeSelect.add(new Option(commonLabel, "0"));
			}
			gradeSelect.disabled = maxGrade === 0;
		});
	}

	/* ---------- 2·4. 옆으로 넘기기 (과목 바로가기 · 강의 카드 공통) ---------- */
	function setupSlider(list, prevBtn, nextBtn) {
		if (!list || !prevBtn || !nextBtn) return;

		function update() {
			var max = list.scrollWidth - list.clientWidth;
			prevBtn.disabled = list.scrollLeft <= 2;
			nextBtn.disabled = list.scrollLeft >= max - 2;
		}

		prevBtn.addEventListener("click", function () {
			list.scrollBy({ left: -list.clientWidth * 0.8, behavior: "smooth" });
		});
		nextBtn.addEventListener("click", function () {
			list.scrollBy({ left: list.clientWidth * 0.8, behavior: "smooth" });
		});
		list.addEventListener("scroll", update);
		window.addEventListener("resize", update);
		update();
	}

	setupSlider(
		document.querySelector(".js-sq-list"),
		document.querySelector(".js-sq-prev"),
		document.querySelector(".js-sq-next")
	);

	// 강의 카드 목록이 있으면 좌우 버튼을 붙인다 (카드가 없으면 아무것도 안 함)
	document.querySelectorAll(".js-lec-track").forEach(function (track) {
		var wrap = track.parentElement;
		var prev = document.createElement("button");
		var next = document.createElement("button");
		prev.type = next.type = "button";
		prev.className = "lec-arrow prev";
		next.className = "lec-arrow next";
		prev.setAttribute("aria-label", "이전 강의 보기");
		next.setAttribute("aria-label", "다음 강의 보기");
		prev.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><path d="M15 5l-7 7 7 7" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';
		next.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><path d="M9 5l7 7-7 7" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';
		wrap.appendChild(prev);
		wrap.appendChild(next);
		setupSlider(track, prev, next);
	});

	/* ---------- 3. 맞춤형 강의 탭 (로그인했을 때만 있음) ---------- */
	var tabs = Array.prototype.slice.call(document.querySelectorAll('.tabs [role="tab"]'));

	function selectTab(tab, moveFocus) {
		tabs.forEach(function (t) {
			var selected = t === tab;
			t.setAttribute("aria-selected", selected ? "true" : "false");
			t.tabIndex = selected ? 0 : -1;
			var panel = document.getElementById(t.getAttribute("aria-controls"));
			if (panel) panel.hidden = !selected;
		});
		if (moveFocus) tab.focus();
	}

	tabs.forEach(function (tab, index) {
		tab.addEventListener("click", function () {
			selectTab(tab, false);
		});
		// 왼쪽·오른쪽 화살표로 탭 이동
		tab.addEventListener("keydown", function (e) {
			var move = 0;
			if (e.key === "ArrowRight") move = 1;
			if (e.key === "ArrowLeft") move = -1;
			if (move === 0) return;
			e.preventDefault();
			selectTab(tabs[(index + move + tabs.length) % tabs.length], true);
		});
	});

	/* ---------- 5. 강의 목록 검색 조건 태그 ---------- */
	// 고른 학교급·학년·과목·검색어 + 왼쪽 필터를 태그로 보여 주고, X 를 누르면 그 조건만 비운다 (검색·필터 적용 버튼을 눌러야 적용)
	var filterForm = document.querySelector(".lec-filter");
	var tagList = document.querySelector(".js-lf-tags");
	var tagEmpty = document.querySelector(".js-lf-empty");

	if (filterForm && tagList) {
		var levelField = filterForm.querySelector("#lf-level");
		var gradeField = filterForm.querySelector("#lf-grade");
		var subjectField = filterForm.querySelector("#lf-subject");
		var scopeField = filterForm.querySelector("#lf-scope");
		var keywordField = filterForm.querySelector("#lf-q");
		var sideChecks = filterForm.id ? Array.prototype.slice.call(
				document.querySelectorAll('input[type="checkbox"][form="' + filterForm.id + '"][data-tag]')) : [];

		// 셀렉트에서 고른 글자 (값이 비어 있으면 null)
		function pickedText(select) {
			if (!select || select.disabled || select.value === "") return null;
			return select.options[select.selectedIndex].text;
		}

		function addTag(text, clear) {
			var li = document.createElement("li");
			var btn = document.createElement("button");
			btn.type = "button";
			btn.className = "lf-tag";
			btn.setAttribute("aria-label", text + " 조건 빼기");
			btn.textContent = text;

			var x = document.createElement("span");
			x.className = "lf-tag-x";
			x.setAttribute("aria-hidden", "true");
			x.textContent = "×";
			btn.appendChild(x);

			btn.addEventListener("click", function () {
				clear();
				renderTags();
				// 지운 태그 자리에 포커스가 남도록 다음 태그(없으면 검색창)로 옮긴다
				var next = tagList.querySelector(".lf-tag");
				(next || keywordField || filterForm).focus();
			});
			li.appendChild(btn);
			tagList.appendChild(li);
		}

		function renderTags() {
			tagList.innerHTML = "";

			var level = pickedText(levelField);
			if (level) addTag(level, function () {
				levelField.value = "";
				levelField.dispatchEvent(new Event("change"));   // 학년 목록도 같이 비운다
			});

			var grade = pickedText(gradeField);
			if (grade) addTag(grade, function () { gradeField.value = ""; });

			var subject = pickedText(subjectField);
			if (subject) addTag(subject, function () { subjectField.value = ""; });

			// 왼쪽 필터 체크 (난이도 · 출처 · 자막/수어 / form="lec-search" 로 이 form 에 속함)
			// form.elements 는 태그 버튼을 넣을 때마다 바뀌어서(태그도 form 안) 고정된 목록(querySelectorAll)으로 돈다
			sideChecks.forEach(function (field) {
				if (field.checked) addTag(field.getAttribute("data-tag"), function () { field.checked = false; });
			});

			var keyword = keywordField ? keywordField.value.trim() : "";
			if (keyword) {
				var scope = scopeField && scopeField.value !== "all" ? pickedText(scopeField) : "검색어";
				addTag(scope + " : " + keyword, function () { keywordField.value = ""; });
			}

			if (tagEmpty) tagEmpty.hidden = tagList.children.length > 0;
		}

		// 왼쪽 필터는 form 밖에 있어서 form 의 change 로는 안 잡힌다 -> document 에서 이 form 소속인지 확인
		document.addEventListener("change", function (e) {
			if (e.target.form === filterForm) renderTags();
		});
		if (keywordField) keywordField.addEventListener("input", renderTags);
		renderTags();
	}
});
