/* =====================================================================
   모두의 강의실 공통 스크립트 (현호작성)
   1. 전체 메뉴(☰) 열기·닫기   2. 학년 펼침 메뉴 키보드 지원
   3. 글자 크기 · 고대비      4. 강의 출처 사이트 이동   5. 맨 위로
   6. 최근 본 강의 (오른쪽 바로가기)   7. 읽어주기 (TTS)
   ===================================================================== */
document.addEventListener("DOMContentLoaded", function () {

	var root = document.documentElement;

	// localStorage 는 막혀 있을 수 있어서(시크릿 창 등) 항상 try 로 감싼다
	function load(key) {
		try { return localStorage.getItem(key); } catch (e) { return null; }
	}
	function save(key, value) {
		try { localStorage.setItem(key, value); } catch (e) { }
	}

	// 로그인 회원은 글자 크기·고대비를 서버(DB)에도 저장 -> 다른 기기에서도 같은 설정 (/mypage/a11y/quick, 204 응답)
	function saveServer(params) {
		if (root.getAttribute("data-login") !== "Y" || !window.fetch) return;
		fetch(root.getAttribute("data-ctx") + "/mypage/a11y/quick", {
			method: "POST",
			headers: { "Content-Type": "application/x-www-form-urlencoded" },
			body: params
		}).catch(function () { });
	}

	/* ---------- 1. 전체 메뉴(☰) ---------- */
	var menuBtn = document.querySelector(".all-menu-btn");
	var allMenu = document.getElementById("all-menu");

	function setAllMenu(open) {
		if (!menuBtn || !allMenu) return;
		menuBtn.setAttribute("aria-expanded", open ? "true" : "false");
		allMenu.hidden = !open;
	}

	if (menuBtn && allMenu) {
		menuBtn.addEventListener("click", function () {
			setAllMenu(menuBtn.getAttribute("aria-expanded") !== "true");
		});

		// 메뉴 바깥을 누르면 닫기
		document.addEventListener("click", function (e) {
			if (!allMenu.hidden && !allMenu.contains(e.target) && !menuBtn.contains(e.target)) {
				setAllMenu(false);
			}
		});
	}

	/* ---------- 2. 학년 펼침 메뉴 : Esc 로 닫기 ---------- */
	// 마우스가 나가거나 포커스가 메뉴 밖으로 나가면 다시 펼칠 수 있게 되돌린다
	document.querySelectorAll(".has-sub").forEach(function (item) {
		item.addEventListener("mouseleave", function () {
			item.classList.remove("closed");
		});
		item.addEventListener("focusout", function (e) {
			if (!item.contains(e.relatedTarget)) item.classList.remove("closed");
		});
	});

	document.addEventListener("keydown", function (e) {
		if (e.key !== "Escape") return;

		if (allMenu && !allMenu.hidden) {
			setAllMenu(false);
			menuBtn.focus();
		}
		var focused = document.activeElement;
		var sub = focused && focused.closest ? focused.closest(".has-sub") : null;
		if (sub) {
			sub.querySelector("a").focus();
			sub.classList.add("closed");
		}
	});

	/* ---------- 3. 글자 크기 · 고대비 ---------- */
	var fontSteps = ["normal", "large", "xlarge"];
	var fontNames = { normal: "글자 보통", large: "글자 크게", xlarge: "글자 아주 크게" };
	var fontBtn = document.querySelector(".js-font-size");
	var fontLabel = document.querySelector(".js-font-label");
	var contrastBtn = document.querySelector(".js-contrast");

	function applyFont(step) {
		root.classList.remove("font-large", "font-xlarge");
		if (step !== "normal") root.classList.add("font-" + step);
		if (fontLabel) fontLabel.textContent = fontNames[step];
	}

	var fontNow = load("modo.fontSize");
	if (fontSteps.indexOf(fontNow) < 0) fontNow = "normal";
	applyFont(fontNow);

	if (fontBtn) {
		fontBtn.addEventListener("click", function () {
			fontNow = fontSteps[(fontSteps.indexOf(fontNow) + 1) % fontSteps.length];
			applyFont(fontNow);
			save("modo.fontSize", fontNow);
			saveServer("fontSize=" + fontNow);
		});
	}

	if (contrastBtn) {
		contrastBtn.setAttribute("aria-pressed", root.classList.contains("high-contrast") ? "true" : "false");
		contrastBtn.addEventListener("click", function () {
			var on = !root.classList.contains("high-contrast");
			root.classList.toggle("high-contrast", on);
			contrastBtn.setAttribute("aria-pressed", on ? "true" : "false");
			save("modo.contrast", on ? "Y" : "N");
			saveServer("contrastYn=" + (on ? "Y" : "N"));
		});
	}

	/* ---------- 4. 강의 출처 사이트 이동 (새 창) ---------- */
	var familyBtn = document.querySelector(".js-family-go");
	var familySelect = document.getElementById("family-site");

	if (familyBtn && familySelect) {
		familyBtn.addEventListener("click", function () {
			var url = familySelect.value;
			if (!url) {
				alert("이동할 사이트를 선택해주세요.");
				familySelect.focus();
				return;
			}
			window.open(url, "_blank", "noopener");
		});
	}

	/* ---------- 5. 맨 위로 ---------- */
	var topBtn = document.querySelector(".js-top");
	if (topBtn) {
		topBtn.addEventListener("click", function () {
			window.scrollTo({ top: 0, behavior: "smooth" });
			var main = document.getElementById("main");
			if (main) main.focus({ preventScroll: true });
		});
	}

	/* ---------- 6. 최근 본 강의 (오른쪽 바로가기) ---------- */
	// 강의 상세에 들어가면 브라우저에 저장 (DB 안 씀) · 로그인 회원은 아이디별로 따로 저장
	var RECENT_MAX = 10;         // 저장 개수
	var RECENT_SHOW = 3;         // 한 번에 보이는 개수
	var RECENT_TITLE_MAX = 18;   // 제목 글자 수 (넘으면 … 으로 자름)

	var quickBar = document.querySelector(".quick-bar");
	var member = quickBar ? quickBar.getAttribute("data-member") : "";
	var recentKey = "modo.recent" + (member ? "." + member : "");

	function loadRecent() {
		try {
			var list = JSON.parse(load(recentKey) || "[]");
			return Array.isArray(list) ? list.filter(function (item) { return item && item.id > 0; }) : [];
		} catch (e) {
			return [];
		}
	}

	// 강의 상세 : 지금 강의를 맨 앞에 저장 (이미 있던 강의는 맨 앞으로 옮긴다)
	function saveRecent() {
		var src = document.querySelector("[data-recent-id]");
		if (!src) return;
		var id = Number(src.getAttribute("data-recent-id"));
		if (!(id > 0)) return;

		var list = loadRecent().filter(function (item) { return item.id !== id; });
		list.unshift({ id: id, title: src.getAttribute("data-recent-title") || "" });
		save(recentKey, JSON.stringify(list.slice(0, RECENT_MAX)));
	}
	saveRecent();

	var recentBox = document.querySelector(".quick-recent");
	if (quickBar && recentBox) {
		var recentTrigger = recentBox.querySelector(".quick-recent-trigger");
		var recentList = recentBox.querySelector(".js-recent-list");
		var recentEmpty = recentBox.querySelector(".js-recent-empty");
		var recentPrev = recentBox.querySelector(".js-recent-prev");
		var recentNext = recentBox.querySelector(".js-recent-next");
		var recentCountWrap = recentBox.querySelector(".quick-recent-count");
		var recentCount = recentBox.querySelector(".js-recent-count");
		var recentStart = 0;   // 지금 보이는 첫 번째 칸 번호

		function cutTitle(title) {
			return title.length > RECENT_TITLE_MAX ? title.slice(0, RECENT_TITLE_MAX) + "…" : title;
		}

		function renderRecent() {
			var list = loadRecent();
			recentStart = Math.max(0, Math.min(recentStart, list.length - RECENT_SHOW));

			// 제목은 textContent 로 넣는다 (저장된 글자가 HTML 로 해석되지 않게)
			recentList.innerHTML = "";
			list.slice(recentStart, recentStart + RECENT_SHOW).forEach(function (item) {
				var title = String(item.title);
				var a = document.createElement("a");
				a.className = "quick-recent-item";
				a.href = root.getAttribute("data-ctx") + "/lecture/detail?lecId=" + item.id;
				a.textContent = cutTitle(title);
				a.title = title;
				a.setAttribute("aria-label", title);
				var li = document.createElement("li");
				li.appendChild(a);
				recentList.appendChild(li);
			});

			var has = list.length > 0;
			recentList.hidden = !has;
			recentEmpty.hidden = has;
			recentPrev.hidden = !has;
			recentNext.hidden = !has;
			recentPrev.disabled = recentStart === 0;
			recentNext.disabled = recentStart + RECENT_SHOW >= list.length;
			recentCountWrap.hidden = !has;
			recentCount.textContent = list.length;
		}

		function setRecentOpen(open) {
			recentBox.classList.toggle("is-open", open);
			quickBar.classList.toggle("is-recent-open", open);
			recentTrigger.setAttribute("aria-expanded", open ? "true" : "false");
		}

		// ▲ ▼ : 한 칸씩 넘긴다. 끝에 닿아 버튼이 꺼지면 초점을 첫 번째 강의로 옮긴다
		function moveRecent(step, btn) {
			recentStart += step;
			renderRecent();
			if (btn.disabled) {
				var first = recentList.querySelector("a");
				if (first) first.focus();
			}
		}
		recentPrev.addEventListener("click", function () { moveRecent(-1, recentPrev); });
		recentNext.addEventListener("click", function () { moveRecent(1, recentNext); });

		// 마우스를 올리거나, Tab 으로 들어오거나, 누르면 펼친다
		recentBox.addEventListener("mouseenter", function () { setRecentOpen(true); });
		recentBox.addEventListener("mouseleave", function () { setRecentOpen(false); });
		var recentEscClosed = false;   // Esc 로 닫고 버튼으로 초점을 돌릴 때는 다시 펼치지 않는다
		recentBox.addEventListener("focusin", function () {
			if (recentEscClosed) { recentEscClosed = false; return; }
			setRecentOpen(true);
		});
		recentBox.addEventListener("focusout", function (e) {
			if (!recentBox.contains(e.relatedTarget)) setRecentOpen(false);
		});
		recentTrigger.addEventListener("click", function () { setRecentOpen(true); });
		document.addEventListener("click", function (e) {
			if (!recentBox.contains(e.target)) setRecentOpen(false);
		});
		recentBox.addEventListener("keydown", function (e) {
			if (e.key !== "Escape") return;
			setRecentOpen(false);
			if (document.activeElement !== recentTrigger) {
				recentEscClosed = true;
				recentTrigger.focus();
			}
		});

		// 뒤로가기로 돌아온 화면(브라우저에 저장된 화면)도 최신 목록으로 다시 그린다
		window.addEventListener("pageshow", function (e) {
			if (!e.persisted) return;
			saveRecent();
			recentStart = 0;
			setRecentOpen(false);
			renderRecent();
		});
		// 다른 탭에서 강의를 보면 이 탭 목록도 바꾼다
		window.addEventListener("storage", function (e) {
			if (e.key === recentKey) renderRecent();
		});

		renderRecent();
	}

	/* ---------- 7. 읽어주기 (TTS) ---------- */
	// 상단 바의 읽어주기 버튼 (접근성 설정에서 켠 회원만 있음 / 읽는 중이면 aria-pressed="true" 로 초록 굵게)
	// 고른(드래그한) 글자가 있으면 그 부분만, 없으면 화면 본문(#main)을 설정한 속도로 읽는다 / 다시 누르면 멈춤
	var ttsBtn = document.querySelector(".js-tts");

	if (ttsBtn && !("speechSynthesis" in window)) {
		ttsBtn.parentElement.hidden = true;   // 읽어주기를 못 하는 브라우저면 버튼을 숨긴다
	} else if (ttsBtn) {
		var ttsLabel = ttsBtn.querySelector(".js-tts-label");
		var ttsRate = parseFloat(ttsBtn.getAttribute("data-rate")) || 1;
		var ttsPicked = "";

		function setReading(on) {
			ttsBtn.classList.toggle("is-reading", on);
			ttsBtn.setAttribute("aria-pressed", on ? "true" : "false");
			ttsLabel.textContent = on ? "읽기 멈춤" : "읽어주기";
		}

		function stopReading() {
			window.speechSynthesis.cancel();
			setReading(false);
		}

		// 줄 단위로, 긴 줄은 문장 단위로 나눈다 (긴 글을 한 번에 넘기면 브라우저가 중간에 멈추는 경우가 있음)
		function splitText(text) {
			var chunks = [];
			text.split(/\n+/).forEach(function (line) {
				line = line.replace(/\s+/g, " ").trim();
				if (!line) return;
				if (line.length <= 200) {
					chunks.push(line);
					return;
				}
				var cur = "";
				(line.match(/[^.!?]+[.!?]*\s*/g) || [line]).forEach(function (part) {
					if (cur && (cur + part).length > 200) {
						chunks.push(cur);
						cur = "";
					}
					cur += part;
				});
				if (cur.trim()) chunks.push(cur);
			});
			return chunks;
		}

		// 마우스로 누르는 순간 고른 글자가 풀릴 수 있어서 미리 기억해 둔다
		ttsBtn.addEventListener("mousedown", function () {
			ttsPicked = String(window.getSelection()).trim();
		});

		ttsBtn.addEventListener("click", function () {
			if (window.speechSynthesis.speaking || window.speechSynthesis.pending) {
				stopReading();
				return;
			}
			var main = document.getElementById("main");
			var text = ttsPicked || String(window.getSelection()).trim() || (main ? main.innerText : "");
			ttsPicked = "";

			var chunks = splitText(text);
			if (chunks.length === 0) return;

			chunks.forEach(function (chunk, i) {
				var u = new SpeechSynthesisUtterance(chunk);
				u.lang = "ko-KR";
				u.rate = ttsRate;
				if (i === chunks.length - 1) {
					u.onend = function () { setReading(false); };
				}
				u.onerror = function () { setReading(false); };
				window.speechSynthesis.speak(u);
			});
			setReading(true);
		});

		// Esc 로도 멈추고, 다른 화면으로 넘어가면 읽던 것을 멈춘다
		document.addEventListener("keydown", function (e) {
			if (e.key === "Escape" && ttsBtn.classList.contains("is-reading")) stopReading();
		});
		window.addEventListener("pagehide", function () {
			window.speechSynthesis.cancel();
		});
	}
});
