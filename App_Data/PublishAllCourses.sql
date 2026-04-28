UPDATE Courses SET Status = 'Accepted' WHERE Status IS NULL OR Status = 'Draft' OR Status = 'PendingReview';
