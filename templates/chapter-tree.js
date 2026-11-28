document.querySelectorAll("#sidebar .section").forEach((children, index) => {
  const parent = children.previousElementSibling;
  const link = parent.querySelector(":scope > a");
  if (!link) return;
  const toggle = document.createElement("button");
  toggle.type = "button";
  toggle.className = "branch-toggle";
  children.id = "chapter-children-" + index;
  toggle.setAttribute("aria-controls", children.id);
  toggle.setAttribute("aria-label", link.textContent.trim() + " subpages");
  function expand(open) {
    children.hidden = !open;
    toggle.setAttribute("aria-expanded", String(open));
  }
  expand(link.matches(".active") || Boolean(children.querySelector("a.active")));
  toggle.addEventListener("click", () => expand(children.hidden));
  parent.prepend(toggle);
});
