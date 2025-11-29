from flask import Flask, render_template, request, redirect, url_for, session, flash
import psycopg2
from psycopg2.extras import RealDictCursor
from datetime import date, timedelta
from werkzeug.security import generate_password_hash, check_password_hash
import os

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "dev-super-secret-key")

DB_CONFIG = {
    "dbname": "LibraryDB",
    "user": "postgres",
    "password": "12345678",
    "host": "localhost", 
    "port": 5432
}

def get_db_conn():
    return psycopg2.connect(**DB_CONFIG)

# ------------------- Helpers -------------------
def login_required(fn):
    from functools import wraps
    @wraps(fn)
    def wrapper(*args, **kwargs):
        if 'user_id' not in session:
            return redirect(url_for('login'))
        return fn(*args, **kwargs)
    return wrapper

def staff_required(fn):
    from functools import wraps
    @wraps(fn)
    def wrapper(*args, **kwargs):
        if session.get('role') != 'staff':
            flash("Access denied: staff only", "danger")
            return redirect(url_for('home'))
        return fn(*args, **kwargs)
    return wrapper

# ------------------- Routes -------------------
@app.route('/')
def home():
    session.clear()
    if 'user_id' in session:
        if session.get('role') == 'staff':
            return redirect(url_for('staff_dashboard'))
        return redirect(url_for('member_dashboard'))
    return render_template('welcome.html')

# --------- Auth ----------
@app.route('/register', methods=['GET','POST'])
def register():
    if request.method == 'POST':
        full_name = request.form['full_name'].strip()
        email = request.form['email'].strip().lower()
        password = request.form['password']
        confirm_password = request.form.get('confirm_password')
        role = 'member'

        # ✅ Password confirmation check
        if password != confirm_password:
            flash("Passwords do not match", "danger")
            return redirect(url_for('register'))

        if not full_name or not email or not password:
            flash("Please fill all fields", "warning")
            return redirect(url_for('register'))

        pw_hash = generate_password_hash(password)
        conn = get_db_conn()
        cur = conn.cursor()
        try:
            cur.execute("INSERT INTO users (full_name, email, password_hash, role) VALUES (%s,%s,%s,%s)",
                        (full_name, email, pw_hash, role))
            conn.commit()
            flash("Registered successfully. Please login.", "success")
            return redirect(url_for('login'))
        except psycopg2.errors.UniqueViolation:
            conn.rollback()
            flash("Email already registered", "danger")
        except Exception as e:
            conn.rollback()
            flash("Error registering user", "danger")
            print("Register error:", e)
        finally:
            cur.close()
            conn.close()

    return render_template('register.html')

@app.route('/login', methods=['GET','POST'])
def login():
    if request.method=='POST':
        email = request.form['email'].strip().lower()
        password = request.form['password']

        conn = get_db_conn()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute("SELECT user_id, full_name, email, password_hash, role FROM users WHERE email=%s", (email,))
        user = cur.fetchone()
        cur.close()
        conn.close()

        if not user or not check_password_hash(user['password_hash'], password):
            flash("Invalid credentials", "danger")
            return redirect(url_for('login'))

        session['user_id'] = user['user_id']
        session['name'] = user['full_name']
        session['role'] = user['role']
        flash(f"Welcome, {user['full_name']}!", "success")

        if user['role'] == 'staff':
            return redirect(url_for('staff_dashboard'))
        return redirect(url_for('member_dashboard'))

    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    flash("Logged out", "info")
    return redirect(url_for('home'))

# --------- Staff (admin) ----------
@app.route('/staff/dashboard')
@staff_required
def staff_dashboard():
    return render_template('staff_dashboard.html')

@app.route('/staff/categories', methods=['GET','POST'])
@staff_required
def manage_categories():
    conn = get_db_conn(); cur = conn.cursor()
    if request.method == 'POST':
        name = request.form['category_name'].strip()
        if name:
            try:
                cur.execute("INSERT INTO category (category_name) VALUES (%s)", (name,))
                conn.commit()
                flash("Category added", "success")
            except Exception:
                conn.rollback()
                flash("Could not add category (maybe duplicate)", "danger")
    cur.execute("SELECT category_id, category_name FROM category ORDER BY category_name")
    categories = cur.fetchall()
    cur.close(); conn.close()
    return render_template('manage_categories.html', categories=categories)

@app.route('/staff/publishers', methods=['GET','POST'])
@staff_required
def manage_publishers():
    conn = get_db_conn(); cur = conn.cursor()
    if request.method == 'POST':
        name = request.form['publisher_name'].strip()
        if name:
            try:
                cur.execute("INSERT INTO publisher (publisher_name) VALUES (%s)", (name,))
                conn.commit()
                flash("Publisher added", "success")
            except Exception:
                conn.rollback()
                flash("Could not add publisher (maybe duplicate)", "danger")
    cur.execute("SELECT publisher_id, publisher_name FROM publisher ORDER BY publisher_name")
    publishers = cur.fetchall()
    cur.close(); conn.close()
    return render_template('manage_publishers.html', publishers=publishers)

@app.route('/staff/add_book', methods=['GET','POST'])
@staff_required
def staff_add_book():
    conn = get_db_conn(); cur = conn.cursor()
    cur.execute("SELECT category_id, category_name FROM category ORDER BY category_name")
    categories = cur.fetchall()
    cur.execute("SELECT publisher_id, publisher_name FROM publisher ORDER BY publisher_name")
    publishers = cur.fetchall()

    if request.method == 'POST':
        title = request.form['title'].strip()
        author = request.form['author'].strip()
        category_id = request.form.get('category_id') or None
        publisher_id = request.form.get('publisher_id') or None
        total_copies = int(request.form.get('total_copies') or 1)
        try:
            cur.execute("""
                INSERT INTO book (title, author, category_id, publisher_id, total_copies, available_copies, added_by)
                VALUES (%s,%s,%s,%s,%s,%s,%s)
            """, (title, author, category_id, publisher_id, total_copies, total_copies, session['user_id']))
            conn.commit()
            flash("Book added", "success")
            return redirect(url_for('staff_view_books'))
        except Exception as e:
            conn.rollback()
            flash("Error adding book", "danger")
            print("Add book error:", e)

    cur.close(); conn.close()
    return render_template('staff_add_book.html', categories=categories, publishers=publishers)

@app.route('/staff/books')
@staff_required
def staff_view_books():
    conn = get_db_conn(); cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("""
        SELECT b.book_id, b.title, b.author, b.total_copies, b.available_copies,
               c.category_name, p.publisher_name, u.full_name as added_by
        FROM book b
        LEFT JOIN category c ON b.category_id=c.category_id
        LEFT JOIN publisher p ON b.publisher_id=p.publisher_id
        LEFT JOIN users u ON b.added_by = u.user_id
        ORDER BY b.title
    """)
    books = cur.fetchall()
    cur.close(); conn.close()
    return render_template('staff_view_books.html', books=books)

@app.route('/staff/borrow_history')
@staff_required
def staff_borrow_history():
    conn = get_db_conn(); cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("""
        SELECT br.borrow_id, br.borrow_date, br.due_date, br.return_date, 
               br.returned, br.return_requested, br.fine,
               u.full_name as member_name, b.title
        FROM borrow br
        JOIN users u ON br.user_id = u.user_id
        JOIN book b ON br.book_id = b.book_id
        ORDER BY br.borrow_date DESC
    """)
    rows = cur.fetchall()
    cur.close(); conn.close()
    return render_template('staff_borrow_history.html', rows=rows)

# ✅ NEW ROUTE — staff approves return requests
@app.route('/staff/approve_return/<int:borrow_id>')
@staff_required
def approve_return(borrow_id):
    today = date.today()
    conn = get_db_conn(); cur = conn.cursor()
    cur.execute("SELECT book_id, due_date, returned FROM borrow WHERE borrow_id=%s", (borrow_id,))
    row = cur.fetchone()

    if not row:
        flash("Invalid borrow record", "danger")
    else:
        book_id, due_date, returned = row
        if returned:
            flash("Already returned.", "info")
        else:
            fine = 0
            if today > due_date:
                fine = (today - due_date).days * 10
            cur.execute("""
                UPDATE borrow 
                SET returned=TRUE, return_requested=FALSE, return_date=%s, fine=%s 
                WHERE borrow_id=%s
            """, (today, fine, borrow_id))
            cur.execute("UPDATE book SET available_copies = available_copies + 1 WHERE book_id=%s", (book_id,))
            conn.commit()
            flash("Return approved successfully.", "success")

    cur.close(); conn.close()
    return redirect(url_for('staff_borrow_history'))

# --------- Member ----------
@app.route('/member/dashboard')
@login_required
def member_dashboard():
    if session.get('role') != 'member':
        flash("Members only area", "danger")
        return redirect(url_for('home'))
    return render_template('member_dashboard.html')

@app.route('/books', methods=['GET', 'POST'])
@login_required
def view_books():
    q = request.args.get('q','').strip()
    conn = get_db_conn(); cur = conn.cursor(cursor_factory=RealDictCursor)
    if q:
        cur.execute("""
            SELECT b.book_id, b.title, b.author, b.available_copies,
                   c.category_name, p.publisher_name
            FROM book b
            LEFT JOIN category c ON b.category_id=c.category_id
            LEFT JOIN publisher p ON b.publisher_id=p.publisher_id
            WHERE b.title ILIKE %s OR b.author ILIKE %s
            ORDER BY b.title
        """, (f"%{q}%", f"%{q}%"))
    else:
        cur.execute("""
            SELECT b.book_id, b.title, b.author, b.available_copies,
                   c.category_name, p.publisher_name
            FROM book b
            LEFT JOIN category c ON b.category_id=c.category_id
            LEFT JOIN publisher p ON b.publisher_id=p.publisher_id
            ORDER BY b.title
        """)
    books = cur.fetchall()
    cur.close(); conn.close()
    return render_template('view_books.html', books=books)

@app.route('/borrow/<int:book_id>')
@login_required
def borrow_book(book_id):
    if session.get('role') != 'member':
        flash("Only members can borrow", "danger")
        return redirect(url_for('view_books'))

    user_id = session['user_id']
    today = date.today()
    due = today + timedelta(days=14)

    conn = get_db_conn(); cur = conn.cursor()
    cur.execute("SELECT available_copies FROM book WHERE book_id=%s", (book_id,))
    row = cur.fetchone()
    if not row:
        flash("Book not found", "danger")
        cur.close(); conn.close(); return redirect(url_for('view_books'))
    available = row[0]
    if available <= 0:
        flash("No copies available", "warning")
        cur.close(); conn.close(); return redirect(url_for('view_books'))

    try:
        cur.execute("INSERT INTO borrow (user_id, book_id, borrow_date, due_date) VALUES (%s,%s,%s,%s)",
                    (user_id, book_id, today, due))
        cur.execute("UPDATE book SET available_copies = available_copies - 1 WHERE book_id=%s", (book_id,))
        conn.commit()
        flash("Book borrowed successfully", "success")
    except Exception as e:
        conn.rollback()
        flash("Could not borrow book", "danger")
        print("Borrow error:", e)
    finally:
        cur.close(); conn.close()
    return redirect(url_for('member_borrowed'))

@app.route('/member/borrowed')
@login_required
def member_borrowed():
    if session.get('role') != 'member':
        return redirect(url_for('home'))
    user_id = session['user_id']
    conn = get_db_conn(); cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("""
        SELECT br.borrow_id, b.title, b.author, br.borrow_date, br.due_date, 
               br.return_date, br.returned, br.return_requested, br.fine
        FROM borrow br
        JOIN book b ON br.book_id = b.book_id
        WHERE br.user_id=%s
        ORDER BY br.borrow_date DESC
    """, (user_id,))
    rows = cur.fetchall()
    cur.close(); conn.close()
    return render_template('member_borrowed.html', rows=rows)

@app.route('/return/<int:borrow_id>')
@login_required
def return_book(borrow_id):
    conn = get_db_conn(); cur = conn.cursor()
    cur.execute("SELECT user_id, book_id, returned, return_requested FROM borrow WHERE borrow_id=%s", (borrow_id,))
    row = cur.fetchone()
    if not row:
        flash("Invalid borrow record", "danger")
        cur.close(); conn.close()
        return redirect(url_for('member_borrowed'))

    u_id, book_id, returned, return_requested = row
    if returned:
        flash("This book is already returned.", "info")
    elif return_requested:
        flash("You already requested a return. Please wait for staff approval.", "warning")
    else:
        cur.execute("UPDATE borrow SET return_requested=TRUE WHERE borrow_id=%s", (borrow_id,))
        conn.commit()
        flash("Return request sent to staff. Please wait for approval.", "info")

    cur.close(); conn.close()
    return redirect(url_for('member_borrowed'))

# -------------- Run --------------
if __name__ == '__main__':
    app.run(debug=True)