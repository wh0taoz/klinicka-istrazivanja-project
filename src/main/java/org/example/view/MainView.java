package org.example.view;
// gui uradjen pomocu ai

import com.mongodb.client.MongoCollection;
import com.mongodb.client.model.Filters;
import javafx.beans.property.SimpleStringProperty;
import javafx.geometry.Insets;
import javafx.geometry.Pos;
import javafx.scene.Scene;
import javafx.scene.control.*;
import javafx.scene.layout.*;
import javafx.stage.Stage;
import org.bson.Document;
import org.example.MongoConfig;
import org.example.model.Istrazivanje;
import org.example.model.Izvodjenje;
import org.example.model.RezultatEksperimenta;
import org.example.model.Termin;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MainView {

    private final Stage stage;
    private final BorderPane root;
    private final String username;
    private final Connection connection;
    private VBox content;

    public MainView(Stage stage, String username, Connection connection) {
        this.stage = stage;
        this.username = username;
        this.root = new BorderPane();
        this.root.setStyle("-fx-background-color: #f0f4f8;");
        this.connection = connection;
    }

    public void show() {
        root.setLeft(createSidebar());
        content = new VBox();
        content.setPadding(new Insets(28));
        root.setCenter(content);

        showExperiments();

        Scene scene = new Scene(root, 900, 580);
        stage.setTitle("KlinikaDB");
        stage.setScene(scene);
        stage.setResizable(true);
        stage.show();
    }

    // ───────────────────────── sidebar ─────────────────────────

    private VBox createSidebar() {
        VBox sidebar = new VBox();
        sidebar.setPrefWidth(220);
        sidebar.setStyle(
                "-fx-background-color: #f8f8f8;" +
                        "-fx-border-color: #e0e0e0;" +
                        "-fx-border-width: 0 1 0 0;"
        );

        VBox logo = new VBox(2);
        logo.setPadding(new Insets(20, 16, 16, 16));
        logo.setStyle("-fx-border-color: #e0e0e0; -fx-border-width: 0 0 1 0;");
        Label logoName = new Label("KlinikaDB");
        logoName.setStyle("-fx-font-size: 15; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label logoSub = new Label("Clinical Research System");
        logoSub.setStyle("-fx-font-size: 11; -fx-text-fill: #888;");
        logo.getChildren().addAll(logoName, logoSub);

        VBox nav = new VBox(2);
        nav.setPadding(new Insets(12, 8, 12, 8));
        VBox.setVgrow(nav, Priority.ALWAYS);

        Label expLabel = createNavSectionLabel("EXPERIMENTS");
        Button btnExperiments = createNavButton("All experiments", "●");
        Button btnStatus = createNavButton("Change status", "✎");

        Label sessLabel = createNavSectionLabel("SESSIONS");
        sessLabel.setPadding(new Insets(16, 8, 4, 8));
        Button btnSessions = createNavButton("Delete session", "✕");

        Label mongoLabel = createNavSectionLabel("RESULTS");
        mongoLabel.setPadding(new Insets(16, 8, 4, 8));
        Button btnMongo = createNavButton("Experiment results", "★");

        btnExperiments.setOnAction(e -> {
            resetNavButtons(btnExperiments, btnStatus, btnSessions, btnMongo);
            setNavActive(btnExperiments);
            showExperiments();
        });
        btnStatus.setOnAction(e -> {
            resetNavButtons(btnExperiments, btnStatus, btnSessions, btnMongo);
            setNavActive(btnStatus);
            showChangeStatus();
        });
        btnSessions.setOnAction(e -> {
            resetNavButtons(btnExperiments, btnStatus, btnSessions, btnMongo);
            setNavActive(btnSessions);
            showDeleteSession();
        });
        btnMongo.setOnAction(e -> {
            resetNavButtons(btnExperiments, btnStatus, btnSessions, btnMongo);
            setNavActive(btnMongo);
            showRezultati();
        });

        setNavActive(btnExperiments);

        nav.getChildren().addAll(expLabel, btnExperiments, btnStatus, sessLabel, btnSessions, mongoLabel, btnMongo);

        VBox footer = new VBox(4);
        footer.setPadding(new Insets(12, 16, 16, 16));
        footer.setStyle("-fx-border-color: #e0e0e0; -fx-border-width: 1 0 0 0;");

        HBox userRow = new HBox(10);
        userRow.setAlignment(Pos.CENTER_LEFT);

        StackPane avatar = new StackPane();
        avatar.setPrefSize(30, 30);
        avatar.setStyle(
                "-fx-background-color: #E1F5EE;" +
                        "-fx-background-radius: 15;"
        );
        Label avatarLabel = new Label("DR");
        avatarLabel.setStyle("-fx-font-size: 11; -fx-font-weight: bold; -fx-text-fill: #0F6E56;");
        avatar.getChildren().add(avatarLabel);

        VBox userInfo = new VBox(1);
        Label userName = new Label(username);
        userName.setStyle("-fx-font-size: 13; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label userRole = new Label("Researcher");
        userRole.setStyle("-fx-font-size: 11; -fx-text-fill: #888;");
        userInfo.getChildren().addAll(userName, userRole);

        userRow.getChildren().addAll(avatar, userInfo);
        footer.getChildren().add(userRow);

        sidebar.getChildren().addAll(logo, nav, footer);
        return sidebar;
    }

    private Label createNavSectionLabel(String text) {
        Label lbl = new Label(text);
        lbl.setPadding(new Insets(4, 8, 4, 8));
        lbl.setStyle("-fx-font-size: 10; -fx-text-fill: #aaa; -fx-font-weight: bold;");
        return lbl;
    }

    private Button createNavButton(String text, String icon) {
        Button btn = new Button(icon + "  " + text);
        btn.setMaxWidth(Double.MAX_VALUE);
        btn.setAlignment(Pos.CENTER_LEFT);
        btn.setPadding(new Insets(9, 10, 9, 10));
        btn.setStyle(
                "-fx-background-color: transparent;" +
                        "-fx-background-radius: 8;" +
                        "-fx-font-size: 13;" +
                        "-fx-text-fill: #666;" +
                        "-fx-cursor: hand;" +
                        "-fx-border-width: 0;"
        );
        btn.setOnMouseEntered(e -> {
            if (!btn.getStyle().contains("#E1F5EE")) {
                btn.setStyle(
                        "-fx-background-color: white;" +
                                "-fx-background-radius: 8;" +
                                "-fx-font-size: 13;" +
                                "-fx-text-fill: #1a1a1a;" +
                                "-fx-cursor: hand;" +
                                "-fx-border-width: 0;"
                );
            }
        });
        btn.setOnMouseExited(e -> {
            if (!btn.getStyle().contains("#E1F5EE")) {
                btn.setStyle(
                        "-fx-background-color: transparent;" +
                                "-fx-background-radius: 8;" +
                                "-fx-font-size: 13;" +
                                "-fx-text-fill: #666;" +
                                "-fx-cursor: hand;" +
                                "-fx-border-width: 0;"
                );
            }
        });
        return btn;
    }

    private void setNavActive(Button btn) {
        btn.setStyle(
                "-fx-background-color: #E1F5EE;" +
                        "-fx-background-radius: 8;" +
                        "-fx-font-size: 13;" +
                        "-fx-font-weight: bold;" +
                        "-fx-text-fill: #0F6E56;" +
                        "-fx-cursor: hand;" +
                        "-fx-border-width: 0;"
        );
    }

    private void resetNavButtons(Button... buttons) {
        for (Button btn : buttons) {
            btn.setStyle(
                    "-fx-background-color: transparent;" +
                            "-fx-background-radius: 8;" +
                            "-fx-font-size: 13;" +
                            "-fx-text-fill: #666;" +
                            "-fx-cursor: hand;" +
                            "-fx-border-width: 0;"
            );
        }
    }

    // ───────────────────────── forme ─────────────────────────

    private void showExperiments() {
        content.getChildren().clear();

        Label title = new Label("All experiments");
        title.setStyle("-fx-font-size: 18; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label subtitle = new Label("Overview of planned and completed experiments");
        subtitle.setStyle("-fx-font-size: 13; -fx-text-fill: #888;");

        TableView<Istrazivanje> table = new TableView<>();
        table.setStyle("-fx-font-size: 13;");
        table.setColumnResizePolicy(TableView.CONSTRAINED_RESIZE_POLICY);

        TableColumn<Istrazivanje, String> colNaziv = new TableColumn<>("Name");
        colNaziv.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getNaziv()));

        TableColumn<Istrazivanje, String> colProtokol = new TableColumn<>("Protocol ID");
        colProtokol.setCellValueFactory(data ->
                new SimpleStringProperty(String.valueOf(data.getValue().getProtokol_id())));

        table.getColumns().addAll(colNaziv, colProtokol);
        List<Istrazivanje> lista = Istrazivanje.readAll(connection);
        table.getItems().addAll(lista);

        VBox.setVgrow(table, Priority.ALWAYS);
        VBox.setMargin(title, new Insets(0, 0, 4, 0));
        VBox.setMargin(subtitle, new Insets(0, 0, 16, 0));

        content.getChildren().addAll(title, subtitle, table);
    }

    private void showChangeStatus() {
        content.getChildren().clear();

        Label title = new Label("Change experiment status");
        title.setStyle("-fx-font-size: 18; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label subtitle = new Label("Select an experiment and update its status");
        subtitle.setStyle("-fx-font-size: 13; -fx-text-fill: #888;");

        VBox form = new VBox(12);
        form.setMaxWidth(400);
        VBox.setMargin(form, new Insets(16, 0, 0, 0));

        Label expLabel = createFormLabel("Izvodjenje");
        ComboBox<Izvodjenje> expCombo = new ComboBox<>();
        expCombo.getItems().addAll(Izvodjenje.readAllSaNazivom(connection));
        expCombo.setPromptText("Select izvodjenje");
        expCombo.setMaxWidth(Double.MAX_VALUE);
        styleComboBox(expCombo);

        Label statusLabel = createFormLabel("New status");
        ComboBox<Izvodjenje.Status> statusCombo = new ComboBox<>();
        statusCombo.getItems().addAll(Izvodjenje.Status.values());
        statusCombo.setPromptText("Select status");
        statusCombo.setMaxWidth(Double.MAX_VALUE);
        styleComboBox(statusCombo);

        Label message = new Label();
        message.setWrapText(true);

        Button saveBtn = createPrimaryButton("Save changes");
        saveBtn.setOnAction(e -> {
            if (expCombo.getValue() == null || statusCombo.getValue() == null) {
                message.setStyle("-fx-font-size: 12; -fx-text-fill: #e53935;");
                message.setText("Please select both izvodjenje and status.");
                return;
            }
            try {
                CallableStatement cs = connection.prepareCall("{CALL proc_promeni_status(?, ?)}");
                cs.setInt(1, expCombo.getValue().getIzvodjenje_id());
                cs.setString(2, statusCombo.getValue().name());
                cs.execute();

                message.setStyle("-fx-text-fill: #1D9E75;");
                message.setText("Status updated successfully.");

            } catch (SQLException ex) {
                message.setStyle("-fx-text-fill: #e53935;");
                message.setText("Error updating status.");
            }
        });

        form.getChildren().addAll(expLabel, expCombo, statusLabel, statusCombo, saveBtn, message);

        VBox.setMargin(title, new Insets(0, 0, 4, 0));
        VBox.setMargin(subtitle, new Insets(0, 0, 0, 0));
        content.getChildren().addAll(title, subtitle, form);
    }

    private void showDeleteSession() {
        content.getChildren().clear();

        Label title = new Label("Delete session");
        title.setStyle("-fx-font-size: 18; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label subtitle = new Label("Only sessions from experiments you participate in can be deleted");
        subtitle.setStyle("-fx-font-size: 13; -fx-text-fill: #888;");

        TableView<Termin> table = new TableView<>();
        table.setStyle("-fx-font-size: 13;");
        table.setColumnResizePolicy(TableView.CONSTRAINED_RESIZE_POLICY);

        TableColumn<Termin, String> colDatum = new TableColumn<>("Date");
        colDatum.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getDatum().toString()));

        TableColumn<Termin, String> colPocetak = new TableColumn<>("Start");
        colPocetak.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getVremePocetka().toString()));

        TableColumn<Termin, String> colZavrsetak = new TableColumn<>("End");
        colZavrsetak.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getVremeZavrsetka().toString()));

        TableColumn<Termin, String> colNaziv = new TableColumn<>("Experiment");
        colNaziv.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getNazivIstrazivanja()));

        table.getColumns().addAll(colDatum, colPocetak, colZavrsetak, colNaziv);
        table.getItems().addAll(Termin.readAllSaNazivom(connection));

        VBox.setVgrow(table, Priority.ALWAYS);
        VBox.setMargin(title, new Insets(0, 0, 4, 0));
        VBox.setMargin(subtitle, new Insets(0, 0, 16, 0));

        Label message = new Label();
        message.setWrapText(true);

        Button deleteBtn = createPrimaryButton("Delete session");
        deleteBtn.setOnAction(e -> {
            Termin selected = table.getSelectionModel().getSelectedItem();

            if (selected == null) {
                message.setStyle("-fx-font-size: 12; -fx-text-fill: #e53935;");
                message.setText("Please select a session.");
                return;
            }

            try {
                CallableStatement cs = connection.prepareCall("{CALL proc_obrisi_termin(?, ?)}");
                cs.setInt(1, selected.getTermin_id());
                cs.setString(2, username);
                cs.execute();

                table.getItems().remove(selected);
                message.setStyle("-fx-font-size: 12; -fx-text-fill: #1D9E75;");
                message.setText("Session deleted successfully.");

            } catch (SQLException ex) {
                message.setStyle("-fx-font-size: 12; -fx-text-fill: #e53935;");
                message.setText("You are not allowed to delete this session.");
            }
        });

        content.getChildren().addAll(title, subtitle, table, message, deleteBtn);
    }

    private void showRezultati() {
        content.getChildren().clear();

        Label title = new Label("Experiment results");
        title.setStyle("-fx-font-size: 18; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        Label subtitle = new Label("Successfully completed experiments — click to view details");
        subtitle.setStyle("-fx-font-size: 13; -fx-text-fill: #888;");

        // ucitaj sve dokumente iz MongoDB
        MongoCollection<Document> collection = MongoConfig.getCollection("rezultati_eksperimenata");
        List<RezultatEksperimenta> rezultati = new ArrayList<>();
        for (Document doc : collection.find()) {
            rezultati.add(new RezultatEksperimenta(
                    doc.getInteger("izvodjenje_id"),
                    doc.getString("naziv_istrazivanja"),
                    doc.getString("bolnica"),
                    doc.getString("datum_zavrsetka"),
                    doc.getInteger("trajanje_dana"),
                    doc.getInteger("broj_pacijenata"),
                    doc.getString("zakljucak"),
                    doc.getString("istrazivac_vodeci"),
                    doc.getString("status_publikacije")
            ));
        }

        TableView<RezultatEksperimenta> table = new TableView<>();
        table.setStyle("-fx-font-size: 13;");
        table.setColumnResizePolicy(TableView.CONSTRAINED_RESIZE_POLICY);

        TableColumn<RezultatEksperimenta, String> colNaziv = new TableColumn<>("Experiment");
        colNaziv.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getNaziv_istrazivanja()));

        TableColumn<RezultatEksperimenta, String> colBolnica = new TableColumn<>("Hospital");
        colBolnica.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getBolnica()));

        TableColumn<RezultatEksperimenta, String> colDatum = new TableColumn<>("Completed");
        colDatum.setCellValueFactory(data ->
                new SimpleStringProperty(data.getValue().getDatum_zavrsetka()));

        table.getColumns().addAll(colNaziv, colBolnica, colDatum);
        table.getItems().addAll(rezultati);
        VBox.setVgrow(table, Priority.ALWAYS);

        // detalji panel
        VBox detalji = new VBox(8);
        detalji.setPadding(new Insets(16));
        detalji.setStyle(
                "-fx-background-color: white;" +
                        "-fx-background-radius: 10;" +
                        "-fx-effect: dropshadow(gaussian, rgba(0,0,0,0.06), 10, 0, 0, 2);"
        );
        detalji.setVisible(false);

        Label lblNaziv = new Label();
        lblNaziv.setStyle("-fx-font-size: 14; -fx-font-weight: bold; -fx-text-fill: #1a1a1a;");
        lblNaziv.setWrapText(true);

        Label lblBolnica = new Label();
        lblBolnica.setStyle("-fx-font-size: 12; -fx-text-fill: #888;");

        Label lblInfo = new Label();
        lblInfo.setStyle("-fx-font-size: 12; -fx-text-fill: #555;");

        Label lblZakljucak = new Label();
        lblZakljucak.setStyle("-fx-font-size: 12; -fx-text-fill: #1a1a1a;");
        lblZakljucak.setWrapText(true);

        Label lblIstrazivac = new Label();
        lblIstrazivac.setStyle("-fx-font-size: 12; -fx-text-fill: #555;");

        Label lblStatus = new Label();
        lblStatus.setStyle("-fx-font-size: 12; -fx-text-fill: #1D9E75; -fx-font-weight: bold;");

        detalji.getChildren().addAll(lblNaziv, lblBolnica, lblInfo, new Separator(), lblZakljucak, lblIstrazivac, lblStatus);

        // klik na red -> prikaz detalja iz MongoDB
        table.getSelectionModel().selectedItemProperty().addListener((obs, old, selected) -> {
            if (selected == null) return;

            Document doc = collection.find(
                    Filters.eq("izvodjenje_id", selected.getIzvodjenje_id())
            ).first();

            if (doc == null) return;

            lblNaziv.setText(doc.getString("naziv_istrazivanja"));
            lblBolnica.setText(doc.getString("bolnica"));
            lblInfo.setText("Trajanje: " + doc.getInteger("trajanje_dana") + " dana  ·  " +
                    "Pacijenata: " + doc.getInteger("broj_pacijenata") + "  ·  " +
                    "Završeno: " + doc.getString("datum_zavrsetka"));
            lblZakljucak.setText("Zaključak: " + doc.getString("zakljucak"));
            lblIstrazivac.setText("Vodeći istraživač: " + doc.getString("istrazivac_vodeci"));
            lblStatus.setText("Status publikacije: " + doc.getString("status_publikacije"));
            detalji.setVisible(true);
        });

        VBox.setMargin(title, new Insets(0, 0, 4, 0));
        VBox.setMargin(subtitle, new Insets(0, 0, 16, 0));
        VBox.setMargin(detalji, new Insets(16, 0, 0, 0));

        content.getChildren().addAll(title, subtitle, table, detalji);
    }

    // ───────────────────────── helper metode ─────────────────────────

    private Label createFormLabel(String text) {
        Label lbl = new Label(text);
        lbl.setStyle("-fx-font-size: 12; -fx-text-fill: #555; -fx-font-weight: bold;");
        return lbl;
    }

    private void styleComboBox(ComboBox combo) {
        combo.setStyle(
                "-fx-background-color: #f9f9f9;" +
                        "-fx-border-color: #e0e0e0;" +
                        "-fx-border-radius: 8;" +
                        "-fx-background-radius: 8;" +
                        "-fx-font-size: 13;"
        );
        combo.setPrefHeight(40);
    }

    private Button createPrimaryButton(String text) {
        Button btn = new Button(text);
        btn.setMaxWidth(Double.MAX_VALUE);
        btn.setPrefHeight(42);
        String normal =
                "-fx-background-color: #1D9E75;" +
                        "-fx-background-radius: 10;" +
                        "-fx-text-fill: white;" +
                        "-fx-font-size: 14;" +
                        "-fx-font-weight: bold;" +
                        "-fx-cursor: hand;";
        String hover =
                "-fx-background-color: #0F6E56;" +
                        "-fx-background-radius: 10;" +
                        "-fx-text-fill: white;" +
                        "-fx-font-size: 14;" +
                        "-fx-font-weight: bold;" +
                        "-fx-cursor: hand;";
        btn.setStyle(normal);
        btn.setOnMouseEntered(e -> btn.setStyle(hover));
        btn.setOnMouseExited(e -> btn.setStyle(normal));
        return btn;
    }
}