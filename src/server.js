const { prepareApp } = require("./app");

const port = Number(process.env.PORT || 3000);

prepareApp()
  .then((app) => {
    app.listen(port, () => {
      console.log(`listening on ${port}`);
    });
  })
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });