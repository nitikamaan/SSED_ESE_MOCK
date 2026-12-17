
document.querySelector("#app").innerHTML = `
  <main style="font-family: Arial; text-align: center; margin-top: 100px;">
    <h1>TaskFlow Application</h1>
    <p>Frontend is running successfully.</p>
    <p id="status">Checking backend connection...</p>
  </main>
`;

fetch("/api/health")
  .then(response => response.json())
  .then(data => {
    document.querySelector("#status").textContent =
      "Backend status: " + data.status;
  })
  .catch(() => {
    document.querySelector("#status").textContent =
      "Backend connection unavailable.";
  });
