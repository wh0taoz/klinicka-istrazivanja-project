package org.example;

import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import org.bson.Document;

public class MongoConfig {

    private static MongoClient mongoClient;
    private static MongoDatabase database;

    public static void connect() {
        mongoClient = MongoClients.create("mongodb://localhost:27017");
        database = mongoClient.getDatabase("klinicka_istrazivanja");
    }

    public static MongoCollection<Document> getCollection(String name) {
        return database.getCollection(name);
    }

    public static void disconnect() {
        if (mongoClient != null) {
            mongoClient.close();
        }
    }
}