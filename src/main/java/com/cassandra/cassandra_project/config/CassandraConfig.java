package com.cassandra.cassandra_project.config;

import com.datastax.oss.driver.api.core.CqlSession;
import com.datastax.oss.driver.api.core.config.DriverConfigLoader;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.net.InetSocketAddress;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Configuration
public class CassandraConfig {

    @Value("${cassandra.contact-points}")
    private String contactPoints;

    @Value("${cassandra.keyspace}")
    private String keyspace;

    @Value("${cassandra.local-datacenter}")
    private String localDatacenter;

    @Bean
    public CqlSession cqlSession() {
        List<InetSocketAddress> contactPointsList = Arrays.stream(contactPoints.split(","))
                .map(point -> {
                    String[] parts = point.split(":");
                    return new InetSocketAddress(parts[0].trim(), Integer.parseInt(parts[1].trim()));
                })
                .collect(Collectors.toList());

        return CqlSession.builder()
                .addContactPoints(contactPointsList)
                .withLocalDatacenter(localDatacenter)
                .withKeyspace(keyspace)
                .build();
    }
} 