// Comments on the web page. People write a name and a comment; no account is needed.
// They are stored in a Google Sheet through code/comments.gs (see the README).
// Paste the address of the Google web app here:
const COMMENTS_URL = "https://script.google.com/macros/s/AKfycbz_r34YAzzqRhjWaxw908Pdgr0QDPynWjBfSqPKpct-t66H3WOdVya3HJe3ICx97Z2c/exec";

// All comments are read once and shared by the forms on the page
const allComments = !COMMENTS_URL ? Promise.resolve([])
  : fetch(COMMENTS_URL).then(answer => answer.json()).catch(() => null);

// Add the comments and the form of one figure to an element of the page.
// getLink (optional) returns an address to be saved with the comment.
function commentBox(box, figure, getLink) {
  if (!COMMENTS_URL) { box.textContent = "Comments are not set up yet."; return; }
  box.innerHTML = `
    <h4>Comments</h4>
    <div class="list"></div>
    <form class="comment-form">
      <label>Name<input name="name" maxlength="80" autocomplete="name" required></label>
      <label>Comment<textarea name="text" rows="3" maxlength="3000" required></textarea></label>
      <label class="trap" aria-hidden="true">Leave empty<input name="website" tabindex="-1" autocomplete="off"></label>
      <button class="button">Send comment</button>
      <span role="status"></span>
    </form>`;
  const list = box.querySelector(".list"), form = box.querySelector("form"), status = box.querySelector("[role=status]");
  try { form.name.value = localStorage.getItem("name") || ""; } catch { /* storage not available */ }

  // Comments are shown as plain text
  const add = c => {
    const item = document.createElement("div"), author = document.createElement("b");
    item.className = "comment";
    author.textContent = `${c.name}, ${new Date(c.date).toLocaleDateString("en-GB")}`;
    item.append(author, c.text);
    const page = new URL("explore.html", location.href).href;
    if (c.link && c.link.startsWith(page + "#")) {
      const link = document.createElement("a");
      link.href = c.link; link.textContent = "Open this figure";
      link.onclick = () => setTimeout(() => location.reload());
      item.append(document.createElement("br"), link);
    }
    list.append(item);
  };
  allComments.then(comments => {
    if (!comments) status.textContent = "The comments could not be loaded.";
    else comments.filter(c => c.figure === figure).forEach(add);
  });

  form.onsubmit = async e => {
    e.preventDefault();
    const button = form.querySelector("button");
    const comment = {figure, name: form.name.value.trim(), text: form.text.value.trim(),
                     link: getLink ? getLink() : "", website: form.website.value};
    if (!comment.name || !comment.text) { status.textContent = "Write a name and a comment."; return; }
    button.disabled = true; status.textContent = "Sending...";
    try {
      const answer = await (await fetch(COMMENTS_URL, {method: "POST", body: JSON.stringify(comment)})).json();
      if (!answer.ok) throw new Error();
      add({...comment, date: Date.now()});
      form.text.value = ""; status.textContent = "Comment saved.";
      try { localStorage.setItem("name", comment.name); } catch { /* storage not available */ }
    } catch { status.textContent = "The comment was not saved. Please try again."; }
    button.disabled = false;
  };
}
