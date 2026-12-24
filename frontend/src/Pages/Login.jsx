
import { useState } from 'react'
import './Login.css'

function Login() {
  const [mobile, setMobile] = useState('')
  const [otpSent, setOtpSent] = useState(false)
  const [otp, setOtp] = useState('')

  const handleSendOtp = (event) => {
    event.preventDefault()

    if (mobile.length !== 10) {
      alert('Please enter a valid 10-digit mobile number')
      return
    }

    setOtpSent(true)
  }

  const handleVerifyOtp = (event) => {
    event.preventDefault()

    if (otp.length !== 6) {
      alert('Please enter a valid 6-digit OTP')
      return
    }

    alert('Demo only: OTP verification is not connected yet.')
  }

  return (
    <main className="login-page">
      <section className="food-section">
        <img
          src="https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=1600&auto=format&fit=crop&q=85"
          alt="Fresh healthy food"
          className="food-image"
        />
        <div className="food-overlay"></div>
      </section>

      <section className="login-section">
        <div className="login-content">

          <div className="brand">
            <span className="brand-name">PROTEIN BOWL</span>
            <span className="brand-tagline">EAT FRESH. LIVE BETTER.</span>
          </div>

          <div className="login-heading">
            <span className="login-label">
              {otpSent ? 'MOBILE VERIFICATION' : 'WELCOME TO PROTEIN BOWL'}
            </span>

            <h1>{otpSent ? 'Verify your number' : 'Welcome back'}</h1>

            <p>
              {otpSent
                ? `Enter the OTP sent to +91 ${mobile}`
                : 'Fresh food and better nutrition start here.'}
            </p>
          </div>

          {!otpSent ? (
            <form onSubmit={handleSendOtp}>
              <label htmlFor="mobile">Mobile number</label>

              <div className="mobile-input">
                <span>+91</span>
                <input
                  id="mobile"
                  type="tel"
                  placeholder="Enter mobile number"
                  value={mobile}
                  maxLength={10}
                  onChange={(event) =>
                    setMobile(event.target.value.replace(/\D/g, ''))
                  }
                  required
                />
              </div>

              <button type="submit">Continue with OTP</button>
            </form>
          ) : (
            <form onSubmit={handleVerifyOtp}>
              <label htmlFor="otp">One-time password</label>

              <input
                id="otp"
                type="text"
                inputMode="numeric"
                placeholder="Enter 6-digit OTP"
                maxLength={6}
                value={otp}
                onChange={(event) =>
                  setOtp(event.target.value.replace(/\D/g, ''))
                }
                required
              />

              <button type="submit">Verify OTP</button>

              <button
                type="button"
                className="back-button"
                onClick={() => {
                  setOtpSent(false)
                  setOtp('')
                }}
              >
                Change mobile number
              </button>
            </form>
          )}

          <div className="login-footer">
            <span className="security-dot"></span>
            <small>Secure login with mobile verification</small>
          </div>

        </div>
      </section>
    </main>
  )
}

export default Login
