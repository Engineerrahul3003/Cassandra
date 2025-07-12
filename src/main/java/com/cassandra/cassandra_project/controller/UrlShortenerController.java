package com.cassandra.cassandra_project.controller;

import com.cassandra.cassandra_project.model.CreateUrlRequest;
import com.cassandra.cassandra_project.model.CreateUrlResponse;
import com.cassandra.cassandra_project.model.UrlMapping;
import com.cassandra.cassandra_project.service.UrlShortenerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/urls")
@CrossOrigin(origins = "*")
public class UrlShortenerController {

    @Autowired
    private UrlShortenerService urlShortenerService;

    @PostMapping("/shorten")
    public ResponseEntity<CreateUrlResponse> createShortUrl(@RequestBody CreateUrlRequest request) {
        try {
            CreateUrlResponse response = urlShortenerService.createShortUrl(request);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @GetMapping("/redirect/{shortCode}")
    public ResponseEntity<Void> redirectToOriginalUrl(@PathVariable String shortCode) {
        try {
            String originalUrl = urlShortenerService.getOriginalUrl(shortCode);
            return ResponseEntity.status(HttpStatus.FOUND)
                    .header("Location", originalUrl)
                    .build();
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/{shortCode}")
    public ResponseEntity<UrlMapping> getUrlInfo(@PathVariable String shortCode) {
        try {
            UrlMapping mapping = urlShortenerService.getUrlMapping(shortCode);
            return ResponseEntity.ok(mapping);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    @DeleteMapping("/{shortCode}")
    public ResponseEntity<Void> deleteUrl(@PathVariable String shortCode) {
        try {
            urlShortenerService.deleteUrl(shortCode);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/all")
    public ResponseEntity<Map<String, UrlMapping>> getAllUrls() {
        Map<String, UrlMapping> allUrls = urlShortenerService.getAllUrls();
        return ResponseEntity.ok(allUrls);
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return ResponseEntity.ok("URL Shortener Service is running!");
    }
} 