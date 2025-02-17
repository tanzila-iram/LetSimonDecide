document.addEventListener("DOMContentLoaded", function () {
    const helpDialog = document.getElementById("helpdialog");
    const helpText = document.getElementById("helpText");
    const helpLink = document.getElementById("lnk_help");
    const carylBloom = document.getElementById("lnk_carylbloom");
    const closeButton = document.getElementById("helpCloseBtn");
    let hpclosed = true;

    // Get the translations from data-attributes
    const defaultHelpText = helpLink ? helpLink.getAttribute("data-content") : "";
    const carylBloomText = carylBloom ? carylBloom.getAttribute("data-content") : "";

    // Function to show the modal
    function showHelpDialog(content) {
        helpDialog.style.display = "block";
        helpText.innerHTML = content; // Set the correct content
        hpclosed = false;
    }

    // Function to hide the modal
    function hideHelpDialog() {
        helpDialog.style.display = "none";
        hpclosed = true;
    }

    // Event listener for clicking CarylBloom link
    if (carylBloom) {
        carylBloom.addEventListener("click", function (event) {
            event.preventDefault();
            showHelpDialog(carylBloomText);
        });
    }

    // Event listener for clicking Help link
    if (helpLink) {
        helpLink.addEventListener("click", function (event) {
            event.preventDefault();
            if (hpclosed) {
                showHelpDialog(defaultHelpText);
            } else {
                hideHelpDialog();
            }
        });
    }

    // Event listener to close the modal
    if (closeButton) {
        closeButton.addEventListener("click", function () {
            hideHelpDialog();
        });
    }
});
